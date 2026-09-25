import 'package:flutter/material.dart';
import 'package:mdm/configs/app_info.dart';
import 'package:mdm/configs/theme.dart';
import 'package:mdm/widgets/decorations.dart';

class Sidebar extends StatelessWidget {
  const Sidebar({super.key});

  static const _navItems = <(IconData, String)>[
    (Icons.home_rounded, '首页'),
    (Icons.receipt_long_rounded, '任务详情'),
    (Icons.category_rounded, '类别管理'),
    (Icons.settings_rounded, '设置'),
  ];

  void _showComingSoon(BuildContext context, String label) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('「$label」功能开发中'),
          duration: const Duration(milliseconds: 1200),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 236,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFEFFFF), Color(0xFFF1F7FE)],
        ),
        border: Border(right: BorderSide(color: kBorder)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(24, 30, 24, 0),
            child: Row(
              children: [
                _Logo(),
                SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      kAppName,
                      style: TextStyle(
                        color: kText,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.6,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(kAppSlogan, style: TextStyle(color: kTextSecondary, fontSize: 11)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 30),
          for (final (index, item) in _navItems.indexed)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 3),
              child: _SidebarItem(
                icon: item.$1,
                label: item.$2,
                selected: index == 0,
                onTap: () => _showComingSoon(context, item.$2),
              ),
            ),
          const Spacer(),
          const Text(
            '让下载更简单',
            textAlign: TextAlign.center,
            style: TextStyle(color: Color(0x804A8AFC), fontSize: 12, letterSpacing: 1.2),
          ),
          const SizedBox(height: 4),
          const SizedBox(height: 170, child: SoftScene()),
        ],
      ),
    );
  }
}

class _Logo extends StatelessWidget {
  const _Logo();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF43D6B0), Color(0xFF1FA98F)],
        ),
        borderRadius: BorderRadius.circular(13),
        boxShadow: [BoxShadow(color: kSuccess.withValues(alpha: 0.3), blurRadius: 12, offset: const Offset(0, 5))],
      ),
      child: const Icon(Icons.bolt_rounded, color: Colors.white, size: 24),
    );
  }
}

class _SidebarItem extends StatefulWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _SidebarItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  State<_SidebarItem> createState() => _SidebarItemState();
}

class _SidebarItemState extends State<_SidebarItem> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final color = widget.selected ? kPrimary : kTextSecondary;
    final background = widget.selected
        ? const Color(0xFFDCE9FC)
        : _hovered
            ? const Color(0xFFEFF5FD)
            : Colors.transparent;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(12)),
          child: Row(
            children: [
              Icon(widget.icon, color: color, size: 20),
              const SizedBox(width: 12),
              Text(
                widget.label,
                style: TextStyle(
                  color: color,
                  fontSize: 14,
                  fontWeight: widget.selected ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
