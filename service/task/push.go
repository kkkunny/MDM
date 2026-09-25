package task

import (
	"context"
	"sync/atomic"
	"time"

	"github.com/kkkunny/MDM/config"
	"github.com/kkkunny/MDM/model/dto"
)

// 推送轮询策略：
//   - fast：存在活跃任务或刚发生过用户操作（settle 窗口）时快速拉取，保证状态变化及时下发
//   - slow：全部空闲时退避，降低下游压力
const (
	pushFastInterval   = time.Millisecond * 500
	pushSlowInterval   = time.Second * 5
	pushSettleDuration = time.Second * 3

	// PushHeartbeatInterval SSE 心跳间隔
	PushHeartbeatInterval = time.Second * 15
)

// pushWakeCh 通知队列，当有更新时被触发
var pushWakeCh = make(chan struct{}, 1)

// lastNotifyAtNano 最近一次任务变更通知时间，用于判断 settle 窗口
var lastNotifyAtNano atomic.Int64

// NotifyTasksChanged 唤醒推送循环，立即拉取并推送最新任务数据
func NotifyTasksChanged() {
	lastNotifyAtNano.Store(time.Now().UnixNano())
	select {
	case pushWakeCh <- struct{}{}:
	default:
	}
}

// StartPushLoop 启动后台推送循环，任务数据变化时通过 PushHub 广播给所有 SSE 订阅者
func StartPushLoop(ctx context.Context) {
	tasks, err := GetAllTasks(ctx, true)
	if err != nil {
		panic(err)
	}
	pushHub.Update(tasks)

	timer := time.NewTimer(nextPushInterval(tasks))
	defer timer.Stop()

	for {
		select {
		case <-ctx.Done():
			return
		case <-timer.C:
		case <-pushWakeCh:
			drainTimer(timer)
		}

		latestTasks, err := GetAllTasks(ctx, true)
		if err != nil {
			_ = config.Logger.Error(err)
			resetTimer(timer, nextPushInterval(nil))
			continue
		}
		pushHub.Update(latestTasks)
		resetTimer(timer, nextPushInterval(latestTasks))
	}
}

// nextPushInterval 根据当前任务与最近的用户操作计算下一轮拉取间隔
func nextPushInterval(tasks []dto.Task) time.Duration {
	if time.Since(time.Unix(0, lastNotifyAtNano.Load())) < pushSettleDuration {
		return pushFastInterval
	}
	for _, task := range tasks {
		if isActivePhase(task.Phase()) {
			return pushFastInterval
		}
	}
	return pushSlowInterval
}

func resetTimer(timer *time.Timer, d time.Duration) {
	drainTimer(timer)
	timer.Reset(d)
}

func drainTimer(timer *time.Timer) {
	if !timer.Stop() {
		select {
		case <-timer.C:
		default:
		}
	}
}
