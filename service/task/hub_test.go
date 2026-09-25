package task

import (
	"sync"
	"testing"
	"time"

	xldto "github.com/kkkunny/xunlei/dto"

	"github.com/kkkunny/MDM/model/dto"
	"github.com/kkkunny/MDM/model/vo"
)

func xlTask(id, name string, phase xldto.TaskPhase, progress int64) dto.Task {
	var speed int64
	if phase == xldto.TaskPhaseTypeRunning {
		speed = 100
	}
	return dto.TaskFromXL(&xldto.TaskInfo{
		ID:          id,
		Name:        name,
		Phase:       phase,
		Progress:    progress,
		FileSize:    1000,
		Speed:       speed,
		CreatedTime: time.Unix(0, 0),
	})
}

func eventTaskPhases(event *vo.TaskEvent) map[string]vo.TaskPhase {
	phases := make(map[string]vo.TaskPhase, len(event.Tasks))
	for _, task := range event.Tasks {
		phases[task.Id] = task.Phase
	}
	return phases
}

func TestPushHubUpdateDiffAndSnapshot(t *testing.T) {
	hub := newPushHub()
	hub.Update([]dto.Task{
		xlTask("t1", "task-1", xldto.TaskPhaseTypeRunning, 10),
		xlTask("t2", "task-2", xldto.TaskPhaseTypeComplete, 100),
	})

	snapshot := hub.Snapshot()
	if snapshot.Type != vo.TaskEventType_TetFull {
		t.Fatalf("snapshot type = %v, want full", snapshot.Type)
	}
	if len(snapshot.Tasks) != 2 {
		t.Fatalf("snapshot tasks = %d, want 2", len(snapshot.Tasks))
	}

	sub := hub.Subscribe()
	defer sub.Close()
	if event := sub.TakeEvent(); event != nil {
		t.Fatalf("new subscriber got dirty event: %v", event)
	}

	// t1 进度变化、t2 被删除、t3 新增
	hub.Update([]dto.Task{
		xlTask("t1", "task-1", xldto.TaskPhaseTypeRunning, 20),
		xlTask("t3", "task-3", xldto.TaskPhaseTypePending, 0),
	})

	event := sub.TakeEvent()
	if event == nil {
		t.Fatal("want incremental event, got nil")
	}
	if event.Type != vo.TaskEventType_TetUpsert {
		t.Fatalf("event type = %v, want upsert", event.Type)
	}
	phases := eventTaskPhases(event)
	if len(phases) != 2 || phases["XL|t1"] != vo.TaskPhase_TpDownRunning || phases["XL|t3"] != vo.TaskPhase_TpDownQueued {
		t.Fatalf("event tasks = %v, want t1 running + t3 queued", phases)
	}
	if got := event.Tasks[0].DownloadStats.GetSize(); got != 200 {
		t.Fatalf("t1 done size = %d, want 200", got)
	}
	if len(event.RemovedIds) != 1 || event.RemovedIds[0] != "XL|t2" {
		t.Fatalf("removed ids = %v, want [XL|t2]", event.RemovedIds)
	}
	if event := sub.TakeEvent(); event != nil {
		t.Fatalf("dirty should be drained: %v", event)
	}
}

func TestPushHubSlowSubscriberCoalesces(t *testing.T) {
	hub := newPushHub()
	hub.Update([]dto.Task{
		xlTask("t1", "task-1", xldto.TaskPhaseTypeRunning, 10),
		xlTask("t2", "task-2", xldto.TaskPhaseTypeRunning, 10),
	})

	sub := hub.Subscribe()
	defer sub.Close()

	// 订阅者一直没取事件，中间发生多轮变化
	hub.Update([]dto.Task{
		xlTask("t1", "task-1", xldto.TaskPhaseTypeRunning, 20),
		xlTask("t2", "task-2", xldto.TaskPhaseTypeRunning, 10),
	})
	hub.Update([]dto.Task{
		xlTask("t1", "task-1", xldto.TaskPhaseTypeRunning, 30),
	})

	event := sub.TakeEvent()
	if event == nil {
		t.Fatal("want coalesced event, got nil")
	}
	if len(event.Tasks) != 1 || event.Tasks[0].Id != "XL|t1" {
		t.Fatalf("event tasks = %v, want only XL|t1", eventTaskPhases(event))
	}
	if got := event.Tasks[0].DownloadStats.GetSize(); got != 300 {
		t.Fatalf("coalesced done size = %d, want latest 300", got)
	}
	if len(event.RemovedIds) != 1 || event.RemovedIds[0] != "XL|t2" {
		t.Fatalf("removed ids = %v, want [XL|t2]", event.RemovedIds)
	}
}

func TestPushHubOptimisticPause(t *testing.T) {
	hub := newPushHub()
	running := xlTask("t1", "task-1", xldto.TaskPhaseTypeRunning, 10)
	hub.Update([]dto.Task{running})

	sub := hub.Subscribe()
	defer sub.Close()

	hub.ApplyOptimistic(vo.Operate_OpPause, running.ID())
	event := sub.TakeEvent()
	if event == nil || len(event.Tasks) != 1 || event.Tasks[0].Phase != vo.TaskPhase_TpDownPaused {
		t.Fatalf("want optimistic paused event, got %v", event)
	}
	if got := event.Tasks[0].DownloadStats.GetSpeed(); got != 0 {
		t.Fatalf("paused speed = %d, want 0", got)
	}

	// 下游尚未反映，仍是 running：不应回退、也不应重复下发
	hub.Update([]dto.Task{running})
	if event := sub.TakeEvent(); event != nil {
		t.Fatalf("override active, unexpected event: %v", event)
	}

	// 下游追上：静默确认，不产生变化
	hub.Update([]dto.Task{xlTask("t1", "task-1", xldto.TaskPhaseTypePaused, 10)})
	if event := sub.TakeEvent(); event != nil {
		t.Fatalf("override confirmed, unexpected event: %v", event)
	}

	// 后续真实状态变化正常下发
	hub.Update([]dto.Task{xlTask("t1", "task-1", xldto.TaskPhaseTypeRunning, 30)})
	event = sub.TakeEvent()
	if event == nil || len(event.Tasks) != 1 || event.Tasks[0].Phase != vo.TaskPhase_TpDownRunning {
		t.Fatalf("want running event after confirm, got %v", event)
	}
}

func TestPushHubOptimisticDelete(t *testing.T) {
	hub := newPushHub()
	task := xlTask("t1", "task-1", xldto.TaskPhaseTypeRunning, 10)
	hub.Update([]dto.Task{task})

	sub := hub.Subscribe()
	defer sub.Close()

	hub.ApplyOptimistic(vo.Operate_OpDelete, task.ID())
	event := sub.TakeEvent()
	if event == nil || len(event.Tasks) != 0 || len(event.RemovedIds) != 1 || event.RemovedIds[0] != "XL|t1" {
		t.Fatalf("want optimistic removal event, got %v", event)
	}

	// 下游尚未删除：任务不得重新出现
	hub.Update([]dto.Task{xlTask("t1", "task-1", xldto.TaskPhaseTypeRunning, 10)})
	if event := sub.TakeEvent(); event != nil {
		t.Fatalf("override active, unexpected event: %v", event)
	}
	if tasks := hub.Snapshot().Tasks; len(tasks) != 0 {
		t.Fatalf("snapshot tasks = %d, want 0", len(tasks))
	}

	// 下游删除完成：静默确认
	hub.Update(nil)
	if event := sub.TakeEvent(); event != nil {
		t.Fatalf("override confirmed, unexpected event: %v", event)
	}
}

func TestPushHubSubscribeWithSnapshot(t *testing.T) {
	hub := newPushHub()
	hub.Update([]dto.Task{xlTask("t1", "task-1", xldto.TaskPhaseTypeRunning, 10)})

	sub, snapshot := hub.SubscribeWithSnapshot()
	defer sub.Close()
	if snapshot.Type != vo.TaskEventType_TetFull || len(snapshot.Tasks) != 1 {
		t.Fatalf("snapshot = %v, want full with 1 task", snapshot)
	}

	hub.Update([]dto.Task{xlTask("t1", "task-1", xldto.TaskPhaseTypeRunning, 20)})
	event := sub.TakeEvent()
	if event == nil || len(event.Tasks) != 1 {
		t.Fatalf("want incremental event after snapshot, got %v", event)
	}
}

func TestPushHubOverrideTimeout(t *testing.T) {
	oldTTL := optimisticOverrideTTL
	optimisticOverrideTTL = time.Millisecond * 20
	defer func() {
		optimisticOverrideTTL = oldTTL
	}()

	hub := newPushHub()
	running := xlTask("t1", "task-1", xldto.TaskPhaseTypeRunning, 10)
	hub.Update([]dto.Task{running})

	sub := hub.Subscribe()
	defer sub.Close()

	hub.ApplyOptimistic(vo.Operate_OpPause, running.ID())
	if event := sub.TakeEvent(); event == nil {
		t.Fatal("want optimistic paused event, got nil")
	}

	time.Sleep(optimisticOverrideTTL + time.Millisecond*10)
	// 下游始终没有暂停，超时后应回退真实状态并下发
	hub.Update([]dto.Task{running})
	event := sub.TakeEvent()
	if event == nil || len(event.Tasks) != 1 || event.Tasks[0].Phase != vo.TaskPhase_TpDownRunning {
		t.Fatalf("want fallback running event, got %v", event)
	}
}

func TestPushHubConcurrent(t *testing.T) {
	hub := newPushHub()
	stop := make(chan struct{})
	var wg sync.WaitGroup

	wg.Add(1)
	go func() {
		defer wg.Done()
		for i := 0; ; i++ {
			select {
			case <-stop:
				return
			default:
			}
			hub.Update([]dto.Task{
				xlTask("t1", "task-1", xldto.TaskPhaseTypeRunning, int64(i%100)),
				xlTask("t2", "task-2", xldto.TaskPhaseTypePending, 0),
			})
		}
	}()

	wg.Add(1)
	go func() {
		defer wg.Done()
		for {
			select {
			case <-stop:
				return
			default:
			}
			sub := hub.Subscribe()
			_ = sub.Wake()
			_ = sub.TakeEvent()
			_ = hub.Snapshot()
			sub.Close()
		}
	}()

	for i := 0; i < 1000; i++ {
		hub.ApplyOptimistic(vo.Operate_OpPause, "XL|t1")
		hub.ApplyOptimistic(vo.Operate_OpDelete, "XL|t2")
		_ = hub.Snapshot()
	}

	close(stop)
	wg.Wait()
}
