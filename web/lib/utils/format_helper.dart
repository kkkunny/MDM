class FormatHelper {
  static String formatSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    if (bytes < 1024 * 1024 * 1024) return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
  }

  static String formatSpeed(double bytesPerSecond) {
    if (bytesPerSecond < 1024) return '${bytesPerSecond.toStringAsFixed(0)} B';
    if (bytesPerSecond < 1024 * 1024) return '${(bytesPerSecond / 1024).toStringAsFixed(1)} KB';
    if (bytesPerSecond < 1024 * 1024 * 1024) {
      return '${(bytesPerSecond / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    return '${(bytesPerSecond / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
  }

  /// 速度文本，如 `12.4 MB/s`
  static String formatSpeedWithUnit(int bytesPerSecond) {
    return '${formatSpeed(bytesPerSecond.toDouble())}/s';
  }

  static String formatDuration(Duration duration) {
    if (duration <= Duration.zero) return '--:--';
    final days = duration.inDays;
    final hours = duration.inHours.remainder(24);
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);
    if (days > 0) return '${days}d ${hours}h';
    if (duration.inHours > 0) return '${hours}h ${minutes}m';
    if (duration.inMinutes > 0) return '${minutes}m ${seconds}s';
    return '${seconds}s';
  }

  /// 剩余时间文本，如 `剩余 5 分 28 秒`
  static String formatRemaining(Duration duration) {
    if (duration <= Duration.zero) return '剩余 --';
    final days = duration.inDays;
    final hours = duration.inHours.remainder(24);
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);
    if (days > 0) return '剩余 $days 天 $hours 小时';
    if (duration.inHours > 0) return '剩余 $hours 小时 $minutes 分';
    if (duration.inMinutes > 0) return '剩余 $minutes 分 $seconds 秒';
    return '剩余 $seconds 秒';
  }

  /// 简短日期文本，如 `03-30 10:24`
  static String formatDateBrief(DateTime dateTime) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(dateTime.month)}-${two(dateTime.day)} ${two(dateTime.hour)}:${two(dateTime.minute)}';
  }

  static String formatDateTime(DateTime dateTime) {
    final diff = DateTime.now().difference(dateTime);
    if (diff.inMinutes < 1) return '刚刚';
    if (diff.inHours < 1) return '${diff.inMinutes}分钟前';
    if (diff.inDays < 1) return '${diff.inHours}小时前';
    if (diff.inDays < 7) return '${diff.inDays}天前';
    return formatDateBrief(dateTime);
  }

  static String formatProgress(double progress, double total) {
    if (total == 0) return '0%';
    final percentage = (progress / total * 100).clamp(0.0, 100.0);
    if (percentage == percentage.roundToDouble()) return '${percentage.toStringAsFixed(0)}%';
    return '${percentage.toStringAsFixed(1)}%';
  }
}
