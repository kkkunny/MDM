import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:mdm/apis/mdm/events.dart';
import 'package:mdm/apis/mdm/task.dart';
import 'package:mdm/models/task.dart';
import 'package:mdm/models/vo/task.pb.dart';

/// 单栏内的状态筛选（等待/进行中/暂停/失败/完成）
enum TaskStatusFilter { queued, running, paused, failed, completed }

extension TaskStatusFilterExtension on TaskStatusFilter {
  String labelFor({required bool download}) => switch (this) {
    TaskStatusFilter.queued => '等待',
    TaskStatusFilter.running => download ? '下载中' : '上传中',
    TaskStatusFilter.paused => '暂停',
    TaskStatusFilter.failed => '失败',
    TaskStatusFilter.completed => '完成',
  };

  Set<TaskPhase> phasesFor({required bool download}) => switch (this) {
    TaskStatusFilter.queued => {
      download ? TaskPhase.TpDownQueued : TaskPhase.TpUpQueued,
    },
    TaskStatusFilter.running => {
      download ? TaskPhase.TpDownRunning : TaskPhase.TpUpRunning,
    },
    TaskStatusFilter.paused => {
      download ? TaskPhase.TpDownPaused : TaskPhase.TpUpPaused,
    },
    TaskStatusFilter.failed => {
      download ? TaskPhase.TpDownFailed : TaskPhase.TpUpFailed,
    },
    TaskStatusFilter.completed => {
      download ? TaskPhase.TpDownCompleted : TaskPhase.TpUpCompleted,
    },
  };
}

const _reconnectDelay = Duration(seconds: 3);

class TaskProvider extends ChangeNotifier {
  List<Task> _tasks = [];
  bool _isLoading = true;
  String? _error;
  TaskStatusFilter? _dlFilter;
  TaskStatusFilter? _ulFilter;
  String _searchQuery = '';
  StreamSubscription? _eventSubscription;
  Timer? _reconnectTimer;
  bool _disposed = false;

  /// 下载任务（已套用搜索与本栏筛选）
  List<Task> get downloadTasks => _filterTasks(download: true);

  /// 上传任务（已套用搜索与本栏筛选）
  List<Task> get uploadTasks => _filterTasks(download: false);

  bool get isLoading => _isLoading;
  String? get error => _error;
  TaskStatusFilter? get dlFilter => _dlFilter;
  TaskStatusFilter? get ulFilter => _ulFilter;
  String get searchQuery => _searchQuery;
  bool get isConnected => !_isLoading && _error == null;
  OverviewStats get overview => OverviewStats.fromTasks(_tasks);
  int get totalCount => _tasks.length;

  TaskStatusFilter? filterOf({required bool download}) =>
      download ? _dlFilter : _ulFilter;

  /// 某栏在指定状态下的任务数，status 为 null 时表示全部
  int countOf({required bool download, TaskStatusFilter? status}) {
    final phases = status?.phasesFor(download: download);
    return _tasks.where((task) {
      if (download ? !task.phase.isDownload : !task.phase.isUpload) return false;
      return phases == null || phases.contains(task.phase);
    }).length;
  }

  List<Task> _filterTasks({required bool download}) {
    final filter = filterOf(download: download);
    final phases = filter?.phasesFor(download: download);
    final query = _searchQuery.trim().toLowerCase();
    return _tasks.where((task) {
      if (download ? !task.phase.isDownload : !task.phase.isUpload) return false;
      if (phases != null && !phases.contains(task.phase)) return false;
      if (query.isNotEmpty && !task.name.toLowerCase().contains(query)) return false;
      return true;
    }).toList();
  }

  void initialize() {
    _startEvents();
  }

  /// 手动重连（错误重试按钮）
  void retry() {
    if (_disposed) return;
    _reconnectTimer?.cancel();
    _isLoading = true;
    _error = null;
    notifyListeners();
    _startEvents();
  }

  void _startEvents() {
    _reconnectTimer?.cancel();
    _eventSubscription?.cancel();
    _eventSubscription = subscribeTaskEvents().listen(
      (event) {
        _applyEvent(event);
        notifyListeners();
      },
      onError: (e) {
        _error = e.toString();
        _isLoading = false;
        notifyListeners();
        _scheduleReconnect();
      },
      onDone: () {
        _scheduleReconnect();
      },
      cancelOnError: true,
    );
  }

  void _applyEvent(TaskEvent event) {
    switch (event.type) {
      case TaskEventType.TetFull:
        _tasks = event.tasks;
      case TaskEventType.TetUpsert:
        final byId = {for (final t in _tasks) t.id: t};
        for (final t in event.tasks) {
          byId[t.id] = t;
        }
        for (final id in event.removedIds) {
          byId.remove(id);
        }
        _tasks = byId.values.toList();
      case TaskEventType.TetUnknown:
        return;
    }
    _tasks.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    _isLoading = false;
    _error = null;
  }

  void _scheduleReconnect() {
    if (_disposed) return;
    _eventSubscription?.cancel();
    _eventSubscription = null;
    _reconnectTimer?.cancel();
    _reconnectTimer = Timer(_reconnectDelay, () {
      if (_disposed) return;
      _startEvents();
    });
  }

  /// 操作单个任务：先本地乐观更新，请求失败时回滚。
  /// 删除/重试要等下游重建任务，直接乐观移除；服务端乐观覆盖与 SSE 会继续校正
  Future<void> operateTask(String id, Operate operate) async {
    final index = _tasks.indexWhere((t) => t.id == id);
    final original = index >= 0 ? _tasks[index] : null;
    final originalPhase = original?.phase;
    final removeLocally = operate == Operate.OpDelete || operate == Operate.OpRetry;

    if (removeLocally) {
      if (original != null) {
        _tasks.removeWhere((t) => t.id == id);
        notifyListeners();
      }
    } else if (original != null) {
      final phase = _optimisticPhase(original.phase, operate);
      if (phase != null && phase != original.phase) {
        original.phase = phase;
        notifyListeners();
      }
    }

    try {
      await operateTasks(OperateTasksRequest(ids: [id], operate: operate));
    } catch (e) {
      // 请求失败，回滚本地乐观状态，等 SSE 校正
      if (removeLocally) {
        if (original != null && !_tasks.any((t) => t.id == id)) {
          _tasks
            ..add(original)
            ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
        }
      } else if (original != null && originalPhase != null) {
        final current = _tasks.firstWhere((t) => t.id == id, orElse: () => original);
        current.phase = originalPhase;
      }
      notifyListeners();
      rethrow;
    }
  }

  TaskPhase? _optimisticPhase(TaskPhase phase, Operate operate) => switch (operate) {
        Operate.OpPause => phase.isUpload ? TaskPhase.TpUpPaused : TaskPhase.TpDownPaused,
        Operate.OpResume => phase.isUpload ? TaskPhase.TpUpQueued : TaskPhase.TpDownQueued,
        _ => null,
      };

  void toggleFilter({required bool download, required TaskStatusFilter status}) {
    if (download) {
      _dlFilter = _dlFilter == status ? null : status;
    } else {
      _ulFilter = _ulFilter == status ? null : status;
    }
    notifyListeners();
  }

  /// 重置两栏筛选（「全部」）
  void resetFilters() {
    if (_dlFilter == null && _ulFilter == null) return;
    _dlFilter = null;
    _ulFilter = null;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    if (_searchQuery == query) return;
    _searchQuery = query;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _reconnectTimer?.cancel();
    _eventSubscription?.cancel();
    super.dispose();
  }
}
