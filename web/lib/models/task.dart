import 'package:mdm/models/vo/task.pb.dart';

extension TaskPhaseExtension on TaskPhase {
  String get label => switch (this) {
    TaskPhase.TpDownQueued => '等待下载',
    TaskPhase.TpDownRunning => '下载中',
    TaskPhase.TpDownPaused => '暂停下载',
    TaskPhase.TpDownFailed => '下载失败',
    TaskPhase.TpDownCompleted => '下载完成',
    TaskPhase.TpUpQueued => '等待上传',
    TaskPhase.TpUpRunning => '上传中',
    TaskPhase.TpUpPaused => '暂停上传',
    TaskPhase.TpUpFailed => '上传失败',
    TaskPhase.TpUpCompleted => '上传完成',
    _ => '未知状态',
  };

  bool get isDownload => name.startsWith('TpDown');

  bool get isUpload => name.startsWith('TpUp');
}

extension TaskProgressExtension on Task {
  /// 已传输字节数（下载任务为已下载，上传任务为已上传）
  int get doneBytes => phase.isDownload
      ? downloadStats.size.toInt()
      : uploadStats.size.toInt();

  /// 0.0 ~ 1.0 的进度（上传任务的已上传字节可能超过文件大小，需裁剪）
  double get progress {
    final total = size.toInt();
    if (total <= 0) return 0;
    return (doneBytes / total).clamp(0.0, 1.0);
  }

  int get speed => (phase.isDownload ? downloadStats.speed : uploadStats.speed).toInt();

  /// 预计剩余时间，速度未知或已完成时为 null
  Duration? get remaining {
    if (speed <= 0) return null;
    final left = size.toInt() - doneBytes;
    if (left <= 0) return null;
    return Duration(seconds: (left / speed).round());
  }

  DateTime get createdAtTime =>
      DateTime.fromMillisecondsSinceEpoch(createdAt.toInt() * 1000);
}

/// 首页统计口径
class OverviewStats {
  final int downloadSpeed;
  final int uploadSpeed;

  /// 下载任务已下载字节总数
  final int downloaded;

  /// 下载任务文件大小总数
  final int totalSize;

  const OverviewStats({
    required this.downloadSpeed,
    required this.uploadSpeed,
    required this.downloaded,
    required this.totalSize,
  });

  double get progress =>
      totalSize > 0 ? (downloaded / totalSize).clamp(0.0, 1.0) : 0.0;

  factory OverviewStats.fromTasks(List<Task> tasks) {
    const dlActive = [TaskPhase.TpDownQueued, TaskPhase.TpDownRunning];
    const ulActive = [TaskPhase.TpUpQueued, TaskPhase.TpUpRunning];

    var downloadSpeed = 0;
    var uploadSpeed = 0;
    var downloaded = 0;
    var totalSize = 0;
    for (final task in tasks) {
      if (task.phase.isDownload) {
        if (dlActive.contains(task.phase)) {
          downloadSpeed += task.downloadStats.speed.toInt();
        }
        downloaded += task.downloadStats.size.toInt();
        totalSize += task.size.toInt();
      } else if (ulActive.contains(task.phase)) {
        uploadSpeed += task.uploadStats.speed.toInt();
      }
    }
    return OverviewStats(
      downloadSpeed: downloadSpeed,
      uploadSpeed: uploadSpeed,
      downloaded: downloaded,
      totalSize: totalSize,
    );
  }
}
