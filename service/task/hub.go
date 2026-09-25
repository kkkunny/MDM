package task

import (
	"sort"
	"sync"
	"time"

	"google.golang.org/protobuf/proto"

	"github.com/kkkunny/MDM/config"
	"github.com/kkkunny/MDM/model/dto"
	"github.com/kkkunny/MDM/model/vo"
)

// optimisticOverrideTTL 乐观覆盖的最长生效时间，超时后回退真实状态。
// 声明为变量而非常量，便于测试
var optimisticOverrideTTL = time.Second * 3

// pushHub 任务推送状态中心：维护对外有效状态（真实状态叠加乐观覆盖），
// 并为每个订阅者维护待发脏集合。慢订阅者只会晚到、不会丢数据
var pushHub = newPushHub()

type _PushHub struct {
	mu        sync.Mutex
	raw       map[string]dto.Task       // 最近一次拉取的真实任务
	tasks     map[string]*vo.Task       // 当前对外有效状态
	overrides map[string]*_TaskOverride // 乐观覆盖
	subs      map[*PushSubscription]struct{}
}

func newPushHub() *_PushHub {
	return &_PushHub{
		raw:       make(map[string]dto.Task),
		tasks:     make(map[string]*vo.Task),
		overrides: make(map[string]*_TaskOverride),
		subs:      make(map[*PushSubscription]struct{}),
	}
}

// PushSubscription 推送订阅者，由 SSE handler 持有
type PushSubscription struct {
	hub     *_PushHub
	wake    chan struct{}
	dirty   map[string]struct{}
	removed map[string]struct{}
	closed  bool
}

// SubscribeTasks 订阅任务变更推送，同时返回订阅时刻的全量快照，
// 快照与后续增量在同一把锁内生成，保证无缝衔接、不丢中间变更
func SubscribeTasks() (*PushSubscription, *vo.TaskEvent) {
	return pushHub.SubscribeWithSnapshot()
}

// ApplyOptimistic 操作成功后立即把预期状态推送给订阅者，避免等待下游轮询确认造成反馈延迟
func ApplyOptimistic(op vo.Operate, ids ...string) {
	pushHub.ApplyOptimistic(op, ids...)
}

// Update 用一轮真实拉取结果刷新状态，并把变化下发给所有订阅者
func (h *_PushHub) Update(tasks []dto.Task) {
	h.mu.Lock()
	defer h.mu.Unlock()

	h.raw = make(map[string]dto.Task, len(tasks))
	for _, task := range tasks {
		h.raw[task.ID()] = task
	}

	now := time.Now()
	for id, override := range h.overrides {
		var rawTask *vo.Task
		if task, exist := h.raw[id]; exist {
			rawTask = task.ToVO()
		}
		if override.confirmed(rawTask) {
			delete(h.overrides, id)
			continue
		}
		if now.After(override.deadline) {
			_ = config.Logger.Warnf("optimistic override for task `%s` expired, fallback to real state", id)
			delete(h.overrides, id)
		}
	}

	h.refreshLocked()
}

func (h *_PushHub) SubscribeWithSnapshot() (*PushSubscription, *vo.TaskEvent) {
	h.mu.Lock()
	defer h.mu.Unlock()

	return h.newSubLocked(), h.snapshotLocked()
}

func (h *_PushHub) Subscribe() *PushSubscription {
	h.mu.Lock()
	defer h.mu.Unlock()

	return h.newSubLocked()
}

func (h *_PushHub) newSubLocked() *PushSubscription {
	sub := &PushSubscription{
		hub:     h,
		wake:    make(chan struct{}, 1),
		dirty:   make(map[string]struct{}),
		removed: make(map[string]struct{}),
	}
	h.subs[sub] = struct{}{}
	return sub
}

func (h *_PushHub) Snapshot() *vo.TaskEvent {
	h.mu.Lock()
	defer h.mu.Unlock()

	return h.snapshotLocked()
}

func (h *_PushHub) snapshotLocked() *vo.TaskEvent {
	tasks := make([]*vo.Task, 0, len(h.tasks))
	for _, task := range h.tasks {
		tasks = append(tasks, task)
	}
	sort.Slice(tasks, func(i, j int) bool { return tasks[i].Id < tasks[j].Id })
	return &vo.TaskEvent{Type: vo.TaskEventType_TetFull, Tasks: tasks}
}

// ApplyOptimistic 记录乐观覆盖并立即刷新有效状态
func (h *_PushHub) ApplyOptimistic(op vo.Operate, ids ...string) {
	if len(ids) == 0 {
		return
	}

	kind, ok := overrideKindOf(op)
	if !ok {
		return
	}

	h.mu.Lock()
	defer h.mu.Unlock()

	deadline := time.Now().Add(optimisticOverrideTTL)
	for _, id := range ids {
		if kind != _OvRemove {
			if _, exist := h.raw[id]; !exist {
				// 任务尚未出现在本地状态里（例如刚创建），等真实轮询追上即可
				_ = config.Logger.Tracef("skip optimistic override for unknown task `%s`", id)
				continue
			}
		}
		h.overrides[id] = &_TaskOverride{kind: kind, deadline: deadline}
	}
	h.refreshLocked()
}

func overrideKindOf(op vo.Operate) (_OverrideKind, bool) {
	switch op {
	case vo.Operate_OpPause:
		return _OvPause, true
	case vo.Operate_OpResume:
		return _OvResume, true
	case vo.Operate_OpDelete, vo.Operate_OpRetry:
		return _OvRemove, true
	default:
		return 0, false
	}
}

// refreshLocked 重新计算有效状态，并把差异标进各订阅者的脏集合
func (h *_PushHub) refreshLocked() {
	effective := h.buildEffectiveLocked()

	var changed, removed []string
	for id, task := range effective {
		oldTask, exist := h.tasks[id]
		if !exist || !proto.Equal(oldTask, task) {
			changed = append(changed, id)
		}
	}
	for id := range h.tasks {
		if _, exist := effective[id]; !exist {
			removed = append(removed, id)
		}
	}
	h.tasks = effective

	if len(changed) == 0 && len(removed) == 0 {
		return
	}
	for sub := range h.subs {
		for _, id := range changed {
			sub.dirty[id] = struct{}{}
			delete(sub.removed, id)
		}
		for _, id := range removed {
			delete(sub.dirty, id)
			sub.removed[id] = struct{}{}
		}
		select {
		case sub.wake <- struct{}{}:
		default:
		}
	}
}

func (h *_PushHub) buildEffectiveLocked() map[string]*vo.Task {
	effective := make(map[string]*vo.Task, len(h.raw))
	for id, task := range h.raw {
		if override, exist := h.overrides[id]; exist {
			if override.kind == _OvRemove {
				continue
			}
			effective[id] = override.apply(task.ToVO())
			continue
		}
		effective[id] = task.ToVO()
	}
	return effective
}

// Wake 返回推送信号通道，事件到达时被通知；一次信号对应一批合并后的变更
func (s *PushSubscription) Wake() <-chan struct{} {
	return s.wake
}

// TakeEvent 取走当前待发增量；没有变化时返回 nil
func (s *PushSubscription) TakeEvent() *vo.TaskEvent {
	h := s.hub
	h.mu.Lock()
	defer h.mu.Unlock()

	if s.closed || (len(s.dirty) == 0 && len(s.removed) == 0) {
		return nil
	}

	tasks := make([]*vo.Task, 0, len(s.dirty))
	for id := range s.dirty {
		if task, exist := h.tasks[id]; exist {
			tasks = append(tasks, task)
		}
	}
	removedIDs := make([]string, 0, len(s.removed))
	for id := range s.removed {
		removedIDs = append(removedIDs, id)
	}
	s.dirty = make(map[string]struct{})
	s.removed = make(map[string]struct{})

	if len(tasks) == 0 && len(removedIDs) == 0 {
		return nil
	}
	sort.Slice(tasks, func(i, j int) bool { return tasks[i].Id < tasks[j].Id })
	sort.Strings(removedIDs)
	return &vo.TaskEvent{
		Type:       vo.TaskEventType_TetUpsert,
		Tasks:      tasks,
		RemovedIds: removedIDs,
	}
}

// Close 取消订阅
func (s *PushSubscription) Close() {
	h := s.hub
	h.mu.Lock()
	defer h.mu.Unlock()

	if s.closed {
		return
	}
	s.closed = true
	delete(h.subs, s)
}

type _OverrideKind uint8

const (
	_OvPause _OverrideKind = iota
	_OvResume
	_OvRemove
)

type _TaskOverride struct {
	kind     _OverrideKind
	deadline time.Time
}

// confirmed 判断真实状态是否已经追上乐观预期
func (ov *_TaskOverride) confirmed(raw *vo.Task) bool {
	if raw == nil {
		return true
	}
	if ov.kind == _OvRemove {
		return false
	}
	if isTerminalPhase(raw.Phase) {
		return true
	}
	switch ov.kind {
	case _OvPause:
		return raw.Phase == vo.TaskPhase_TpDownPaused || raw.Phase == vo.TaskPhase_TpUpPaused
	case _OvResume:
		return isActivePhase(raw.Phase)
	default:
		return false
	}
}

// apply 把乐观覆盖叠加到真实任务上
func (ov *_TaskOverride) apply(task *vo.Task) *vo.Task {
	overlay := proto.Clone(task).(*vo.Task)
	upload := isUploadPhase(task.Phase)
	switch ov.kind {
	case _OvPause:
		if upload {
			overlay.Phase = vo.TaskPhase_TpUpPaused
		} else {
			overlay.Phase = vo.TaskPhase_TpDownPaused
		}
	case _OvResume:
		if upload {
			overlay.Phase = vo.TaskPhase_TpUpQueued
		} else {
			overlay.Phase = vo.TaskPhase_TpDownQueued
		}
	default:
		return overlay
	}
	if overlay.DownloadStats != nil {
		overlay.DownloadStats.Speed = 0
	}
	if overlay.UploadStats != nil {
		overlay.UploadStats.Speed = 0
	}
	return overlay
}

func isUploadPhase(phase vo.TaskPhase) bool {
	return phase >= vo.TaskPhase_TpUpQueued
}

func isActivePhase(phase vo.TaskPhase) bool {
	switch phase {
	case vo.TaskPhase_TpDownQueued, vo.TaskPhase_TpDownRunning, vo.TaskPhase_TpUpQueued, vo.TaskPhase_TpUpRunning:
		return true
	default:
		return false
	}
}

func isTerminalPhase(phase vo.TaskPhase) bool {
	switch phase {
	case vo.TaskPhase_TpDownFailed, vo.TaskPhase_TpDownCompleted, vo.TaskPhase_TpUpFailed, vo.TaskPhase_TpUpCompleted:
		return true
	default:
		return false
	}
}
