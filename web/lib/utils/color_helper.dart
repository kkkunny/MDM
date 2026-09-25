import 'package:flutter/material.dart';
import 'package:mdm/configs/theme.dart';
import 'package:mdm/models/vo/task.pb.dart';

/// 任务状态主色
Color getStatusColor(TaskPhase phase) {
  final isDownload = phase.name.startsWith('TpDown');
  final suffix = phase.name.replaceFirst('TpDown', '').replaceFirst('TpUp', '');
  return switch (suffix) {
    'Queued' => kNeutral,
    'Running' => isDownload ? kPrimary : kSuccess,
    'Paused' => kWarning,
    'Failed' => kError,
    'Completed' => kSuccess,
    _ => kNeutral,
  };
}

Color getStatusBackgroundColor(TaskPhase phase) =>
    getStatusColor(phase).withValues(alpha: 0.12);

Color getStatusBorderColor(TaskPhase phase) =>
    getStatusColor(phase).withValues(alpha: 0.32);

LinearGradient getPrimaryGradient() => kPrimaryGradient;

/// 进度条渐变色：下载蓝、上传绿、其余按状态色
LinearGradient getProgressGradient(TaskPhase phase) {
  if (phase.name.startsWith('TpUp')) return kSuccessGradient;
  final color = getStatusColor(phase);
  return LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [color.withValues(alpha: 0.75), color],
  );
}
