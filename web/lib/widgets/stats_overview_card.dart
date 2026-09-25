import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:mdm/configs/theme.dart';
import 'package:mdm/models/task.dart';
import 'package:mdm/utils/format_helper.dart';
import 'package:mdm/widgets/decorations.dart';

class StatsOverviewCard extends StatelessWidget {
  final OverviewStats stats;

  const StatsOverviewCard({super.key, required this.stats});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 18),
      decoration: BoxDecoration(
        color: kSurface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: kBorder),
        boxShadow: kCardShadow,
      ),
      child: Row(
        children: [
          Expanded(flex: 4, child: _SpeedSection(download: true, bytesPerSecond: stats.downloadSpeed)),
          const _SectionDivider(),
          Expanded(flex: 4, child: _SpeedSection(download: false, bytesPerSecond: stats.uploadSpeed)),
          const _SectionDivider(),
          Expanded(
            flex: 6,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: _ProgressSection(stats: stats),
            ),
          ),
          const _SectionDivider(),
          const Expanded(flex: 5, child: _DecorationSection()),
        ],
      ),
    );
  }
}

class _SectionDivider extends StatelessWidget {
  const _SectionDivider();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 52,
      margin: const EdgeInsets.symmetric(horizontal: 8),
      color: kBorder,
    );
  }
}

class _SpeedSection extends StatelessWidget {
  final bool download;
  final int bytesPerSecond;

  const _SpeedSection({required this.download, required this.bytesPerSecond});

  @override
  Widget build(BuildContext context) {
    final color = download ? kPrimary : kSuccess;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: download
                    ? const [Color(0xFF6FA9FF), kPrimaryDark]
                    : const [Color(0xFF4BDC97), kSuccessDark],
              ),
              shape: BoxShape.circle,
              boxShadow: [BoxShadow(color: color.withValues(alpha: 0.3), blurRadius: 12, offset: const Offset(0, 5))],
            ),
            child: Icon(
              download ? Icons.arrow_downward_rounded : Icons.arrow_upward_rounded,
              color: Colors.white,
              size: 22,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  download ? '总下载速度' : '总上传速度',
                  style: const TextStyle(color: kTextSecondary, fontSize: 12),
                ),
                const SizedBox(height: 6),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const Icon(Icons.trending_up_rounded, color: kSuccess, size: 14),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        FormatHelper.formatSpeed(bytesPerSecond.toDouble()),
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: kText, fontSize: 22, fontWeight: FontWeight.w700),
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.only(left: 2, bottom: 3),
                      child: Text('/s', style: TextStyle(color: kTextSecondary, fontSize: 12)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProgressSection extends StatelessWidget {
  final OverviewStats stats;

  const _ProgressSection({required this.stats});

  @override
  Widget build(BuildContext context) {
    final progress = stats.progress;
    return Row(
      children: [
        SizedBox(
          width: 78,
          height: 78,
          child: Stack(
            fit: StackFit.expand,
            children: [
              CustomPaint(painter: _RingPainter(progress: progress)),
              Center(
                child: Text(
                  '${(progress * 100).round()}%',
                  style: const TextStyle(color: kText, fontSize: 16, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 18),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('整体进度', style: TextStyle(color: kTextSecondary, fontSize: 12)),
              const SizedBox(height: 6),
              Text(
                '${FormatHelper.formatSize(stats.downloaded)} / ${FormatHelper.formatSize(stats.totalSize)}',
                style: const TextStyle(color: kText, fontSize: 15, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 10),
              _GradientBar(progress: progress),
            ],
          ),
        ),
      ],
    );
  }
}

class _GradientBar extends StatelessWidget {
  final double progress;

  const _GradientBar({required this.progress});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(4),
      child: SizedBox(
        height: 8,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Container(color: const Color(0xFFE9EFF8)),
            FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: progress.clamp(0.0, 1.0),
              child: Container(
                decoration: const BoxDecoration(gradient: kProgressGradient),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DecorationSection extends StatelessWidget {
  const _DecorationSection();

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: SizedBox(
        height: 78,
        child: Stack(
          children: [
            const Positioned.fill(child: SoftScene()),
            Positioned(
              top: 8,
              left: 0,
              right: 0,
              child: Transform.rotate(
                angle: -0.035,
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '下载 · 种子 · 一起成长',
                      style: TextStyle(color: kPrimary, fontSize: 12.5, fontWeight: FontWeight.w500, letterSpacing: 0.4),
                    ),
                    SizedBox(width: 5),
                    Icon(Icons.favorite_rounded, color: kPrimary, size: 13),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  final double progress;

  _RingPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    const strokeWidth = 8.0;
    final rect = Rect.fromLTWH(
      strokeWidth / 2,
      strokeWidth / 2,
      size.width - strokeWidth,
      size.height - strokeWidth,
    );

    final track = Paint()
      ..color = const Color(0xFFE9EFF8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    canvas.drawArc(rect, -math.pi / 2, math.pi * 2, false, track);

    if (progress <= 0) return;
    final shader = const SweepGradient(
      startAngle: -math.pi / 2,
      endAngle: math.pi * 1.5,
      colors: [kPrimaryLight, kSuccess],
    ).createShader(rect);
    final arc = Paint()
      ..shader = shader
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, -math.pi / 2, math.pi * 2 * progress.clamp(0.0, 1.0), false, arc);
  }

  @override
  bool shouldRepaint(covariant _RingPainter oldDelegate) => oldDelegate.progress != progress;
}
