import 'package:flutter/material.dart';
import 'package:mdm/configs/theme.dart';
import 'package:mdm/providers/task_provider.dart';
import 'package:provider/provider.dart';

class FilterBar extends StatelessWidget {
  const FilterBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<TaskProvider>(
      builder: (context, provider, _) {
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          decoration: BoxDecoration(
            color: kSurface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: kBorder),
            boxShadow: kCardShadow,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _DownloadSection(provider: provider)),
              const SizedBox(width: 16),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(left: 20),
                  child: _UploadSection(provider: provider),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _DownloadSection extends StatelessWidget {
  final TaskProvider provider;

  const _DownloadSection({required this.provider});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        _AllPill(provider: provider),
        const SizedBox(width: 12),
        Expanded(
          child: Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              const _GroupTitle(download: true),
              for (final status in TaskStatusFilter.values)
                _StatusChip(provider: provider, download: true, status: status),
            ],
          ),
        ),
      ],
    );
  }
}

class _UploadSection extends StatelessWidget {
  final TaskProvider provider;

  const _UploadSection({required this.provider});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 8,
      runSpacing: 8,
      children: [
        const _GroupTitle(download: false),
        for (final status in TaskStatusFilter.values)
          _StatusChip(provider: provider, download: false, status: status),
      ],
    );
  }
}

class _AllPill extends StatelessWidget {
  final TaskProvider provider;

  const _AllPill({required this.provider});

  @override
  Widget build(BuildContext context) {
    final active = provider.dlFilter == null && provider.ulFilter == null;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: provider.resetFilters,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          decoration: BoxDecoration(
            gradient: active ? kPrimaryGradient : null,
            color: active ? null : kSurface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: active ? Colors.transparent : kBorder),
            boxShadow: active
                ? [BoxShadow(color: kPrimary.withValues(alpha: 0.3), blurRadius: 12, offset: const Offset(0, 5))]
                : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '全部',
                style: TextStyle(
                  color: active ? Colors.white : kTextSecondary,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: active ? Colors.white.withValues(alpha: 0.25) : kSurfaceLight,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '${provider.totalCount}',
                  style: TextStyle(
                    color: active ? Colors.white : kTextSecondary,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GroupTitle extends StatelessWidget {
  final bool download;

  const _GroupTitle({required this.download});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(download ? Icons.bolt_rounded : Icons.upload_rounded, color: kPrimary, size: 17),
        const SizedBox(width: 7),
        Text(
          download ? '下载任务' : '上传任务',
          style: const TextStyle(color: kText, fontSize: 13.5, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}

class _StatusChip extends StatelessWidget {
  final TaskProvider provider;
  final bool download;
  final TaskStatusFilter status;

  const _StatusChip({required this.provider, required this.download, required this.status});

  Color get _color {
    return switch (status) {
      TaskStatusFilter.queued => kNeutral,
      TaskStatusFilter.running => download ? kPrimary : kSuccess,
      TaskStatusFilter.paused => kWarning,
      TaskStatusFilter.failed => kError,
      TaskStatusFilter.completed => kSuccess,
    };
  }

  @override
  Widget build(BuildContext context) {
    final selected = provider.filterOf(download: download) == status;
    final color = _color;
    final count = provider.countOf(download: download, status: status);

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: () => provider.toggleFilter(download: download, status: status),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          decoration: BoxDecoration(
            color: selected ? color.withValues(alpha: 0.12) : kSurface,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: selected ? color.withValues(alpha: 0.38) : kBorder),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
              const SizedBox(width: 5),
              Text(
                status.labelFor(download: download),
                style: TextStyle(
                  color: selected ? color : kTextSecondary,
                  fontSize: 12,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
              const SizedBox(width: 5),
              Text(
                '$count',
                style: TextStyle(
                  color: selected ? color : kTextSecondary,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
