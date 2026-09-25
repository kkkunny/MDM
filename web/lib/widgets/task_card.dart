import 'package:flutter/material.dart';
import 'package:mdm/configs/theme.dart';
import 'package:mdm/models/task.dart';
import 'package:mdm/models/vo/task.pb.dart';
import 'package:mdm/providers/task_provider.dart';
import 'package:mdm/utils/color_helper.dart';
import 'package:mdm/utils/format_helper.dart';
import 'package:mdm/utils/icon_helper.dart';
import 'package:mdm/widgets/common/app_dialog.dart';
import 'package:provider/provider.dart';

class TaskCard extends StatefulWidget {
  final Task task;

  const TaskCard({super.key, required this.task});

  @override
  State<TaskCard> createState() => _TaskCardState();
}

class _TaskCardState extends State<TaskCard> {
  bool _hovered = false;
  bool _busy = false;

  Task get task => widget.task;

  Future<void> _operate(Operate operate) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await context.read<TaskProvider>().operateTask(task.id, operate);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text('操作失败：$e')));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _confirmDelete() async {
    final confirmed = await AppDialog.showConfirmDialog(
      context,
      title: '删除任务',
      content: '确定要删除「${task.name}」吗？已下载的文件会一并删除。',
      confirmText: '删除',
      cancelText: '取消',
      confirmColor: kError,
    );
    if (confirmed == true) {
      await _operate(Operate.OpDelete);
    }
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        decoration: BoxDecoration(
          color: kSurface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: _hovered ? kPrimary.withValues(alpha: 0.3) : kBorder,
          ),
          boxShadow: _hovered ? kCardShadowHover : null,
        ),
        child: Row(
          children: [
            _buildFileTile(),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildTitleRow(),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(child: _buildProgressBar()),
                      const SizedBox(width: 10),
                      SizedBox(
                        width: 48,
                        child: Text(
                          FormatHelper.formatProgress(task.doneBytes.toDouble(), task.size.toDouble()),
                          textAlign: TextAlign.right,
                          style: const TextStyle(color: kTextSecondary, fontSize: 12, fontWeight: FontWeight.w600),
                        ),
                      ),
                      const SizedBox(width: 14),
                      _buildStatsColumn(),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${FormatHelper.formatSize(task.doneBytes)} / ${FormatHelper.formatSize(task.size.toInt())}',
                    style: const TextStyle(color: kTextSecondary, fontSize: 12.5, fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '创建于 ${FormatHelper.formatDateBrief(task.createdAtTime)}',
                    style: const TextStyle(color: kTextSecondary, fontSize: 12),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 14),
            _buildActions(),
          ],
        ),
      ),
    );
  }

  Widget _buildFileTile() {
    final style = task.phase.isUpload
        ? IconHelper.getUploadStyle(task.name)
        : IconHelper.getFileStyle(task.name);
    return Container(
      width: 46,
      height: 46,
      decoration: BoxDecoration(
        color: style.color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(13),
      ),
      child: Icon(style.icon, color: style.color, size: 24),
    );
  }

  Widget _buildTitleRow() {
    final categoryName = task.category.name;
    return Row(
      children: [
        Flexible(
          child: Text(
            task.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: kText, fontSize: 14.5, fontWeight: FontWeight.w600),
          ),
        ),
        const SizedBox(width: 8),
        _buildStatusBadge(),
        if (categoryName.isNotEmpty) ...[
          const SizedBox(width: 8),
          _buildCategoryBadge(categoryName),
        ],
      ],
    );
  }

  Widget _buildStatusBadge() {
    final phase = task.phase;
    final color = getStatusColor(phase);
    final icon = switch (phase) {
      TaskPhase.TpDownRunning => Icons.arrow_downward_rounded,
      TaskPhase.TpUpRunning => Icons.arrow_upward_rounded,
      TaskPhase.TpDownQueued || TaskPhase.TpUpQueued => Icons.schedule_rounded,
      TaskPhase.TpDownPaused || TaskPhase.TpUpPaused => Icons.pause_rounded,
      TaskPhase.TpDownFailed || TaskPhase.TpUpFailed => Icons.error_outline_rounded,
      TaskPhase.TpDownCompleted || TaskPhase.TpUpCompleted => Icons.check_rounded,
      _ => Icons.help_outline_rounded,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: getStatusBackgroundColor(phase),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: getStatusBorderColor(phase)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 12),
          const SizedBox(width: 4),
          Text(
            phase.label,
            style: TextStyle(color: color, fontSize: 11.5, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryBadge(String name) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: kSurfaceLight,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: kBorder),
      ),
      child: Text(name, style: const TextStyle(color: kTextSecondary, fontSize: 11.5)),
    );
  }

  Widget _buildProgressBar() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(4),
      child: SizedBox(
        height: 7,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Container(color: const Color(0xFFE9EFF8)),
            FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: task.progress,
              child: Container(decoration: BoxDecoration(gradient: getProgressGradient(task.phase))),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsColumn() {
    final phase = task.phase;
    final running = phase == TaskPhase.TpDownRunning || phase == TaskPhase.TpUpRunning;
    final completed = phase == TaskPhase.TpDownCompleted || phase == TaskPhase.TpUpCompleted;

    final String speedText;
    if (running) {
      speedText = FormatHelper.formatSpeedWithUnit(task.speed);
    } else if (completed) {
      speedText = '0 B/s';
    } else {
      speedText = '—';
    }

    final String statusText;
    if (running) {
      final remaining = task.remaining;
      statusText = remaining == null ? '即将完成' : FormatHelper.formatRemaining(remaining);
    } else if (completed) {
      statusText = '已完成';
    } else if (phase == TaskPhase.TpDownFailed || phase == TaskPhase.TpUpFailed) {
      statusText = phase.label;
    } else if (phase == TaskPhase.TpDownPaused || phase == TaskPhase.TpUpPaused) {
      statusText = '已暂停';
    } else {
      statusText = '等待中';
    }

    return SizedBox(
      width: 112,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (running) ...[
                Icon(
                  phase.isDownload ? Icons.arrow_downward_rounded : Icons.arrow_upward_rounded,
                  color: kSuccess,
                  size: 13,
                ),
                const SizedBox(width: 3),
              ],
              Text(
                speedText,
                style: TextStyle(
                  color: running || completed ? kText : kTextSecondary,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Text(
            statusText,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: task.phase == TaskPhase.TpDownFailed || task.phase == TaskPhase.TpUpFailed
                  ? kError
                  : kTextSecondary,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActions() {
    final phase = task.phase;
    final canPause = phase == TaskPhase.TpDownRunning || phase == TaskPhase.TpUpRunning;
    final canResume = phase == TaskPhase.TpDownQueued ||
        phase == TaskPhase.TpDownPaused ||
        phase == TaskPhase.TpUpQueued ||
        phase == TaskPhase.TpUpPaused;
    final completed = phase == TaskPhase.TpDownCompleted || phase == TaskPhase.TpUpCompleted;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (canPause)
          _ActionButton(
            icon: Icons.pause_rounded,
            tooltip: '暂停',
            color: kPrimary,
            onTap: _busy ? null : () => _operate(Operate.OpPause),
          ),
        if (canResume)
          _ActionButton(
            icon: Icons.play_arrow_rounded,
            tooltip: '继续',
            color: kSuccess,
            onTap: _busy ? null : () => _operate(Operate.OpResume),
          ),
        if (phase == TaskPhase.TpDownFailed)
          _ActionButton(
            icon: Icons.refresh_rounded,
            tooltip: '重试',
            color: kPrimary,
            onTap: _busy ? null : () => _operate(Operate.OpRetry),
          ),
        if (completed)
          const _ActionButton(
            icon: Icons.check_rounded,
            tooltip: '已完成',
            color: kSuccess,
            onTap: null,
          ),
        const SizedBox(width: 8),
        _ActionButton(
          icon: Icons.delete_outline_rounded,
          tooltip: '删除',
          color: kError,
          onTap: _busy ? null : _confirmDelete,
        ),
      ],
    );
  }
}

class _ActionButton extends StatefulWidget {
  final IconData icon;
  final String tooltip;
  final Color color;
  final VoidCallback? onTap;

  const _ActionButton({
    required this.icon,
    required this.tooltip,
    required this.color,
    required this.onTap,
  });

  @override
  State<_ActionButton> createState() => _ActionButtonState();
}

class _ActionButtonState extends State<_ActionButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: widget.tooltip,
      child: MouseRegion(
        cursor: widget.onTap == null ? SystemMouseCursors.basic : SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: GestureDetector(
          onTap: widget.onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: widget.color.withValues(alpha: _hovered && widget.onTap != null ? 0.2 : 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(widget.icon, color: widget.color, size: 18),
          ),
        ),
      ),
    );
  }
}
