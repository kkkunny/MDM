import 'package:flutter/material.dart';
import 'package:mdm/configs/theme.dart';

class TopBar extends StatelessWidget {
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onAddTask;

  const TopBar({super.key, required this.onSearchChanged, required this.onAddTask});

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
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 4),
      child: Row(
        children: [
          Expanded(child: _SearchField(onChanged: onSearchChanged)),
          const SizedBox(width: 16),
          _AddTaskButton(onPressed: onAddTask),
          const SizedBox(width: 20),
          _IconAction(
            icon: Icons.notifications_none_rounded,
            tooltip: '通知',
            onTap: () => _showComingSoon(context, '通知'),
          ),
          const SizedBox(width: 4),
          _IconAction(
            icon: Icons.help_outline_rounded,
            tooltip: '帮助',
            onTap: () => _showComingSoon(context, '帮助'),
          ),
          const SizedBox(width: 10),
          _UserChip(onTap: () => _showComingSoon(context, '个人中心')),
        ],
      ),
    );
  }
}

class _SearchField extends StatelessWidget {
  final ValueChanged<String> onChanged;

  const _SearchField({required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 46,
      decoration: BoxDecoration(
        color: kSurface,
        borderRadius: BorderRadius.circular(23),
        border: Border.all(color: kBorder),
      ),
      child: TextField(
        onChanged: onChanged,
        style: const TextStyle(color: kText, fontSize: 14),
        decoration: const InputDecoration(
          hintText: '搜索任务名称、链接或文件...',
          hintStyle: TextStyle(color: kTextSecondary, fontSize: 14),
          prefixIcon: Icon(Icons.search_rounded, color: kTextSecondary, size: 20),
          filled: false,
          isDense: true,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(vertical: 14),
        ),
      ),
    );
  }
}

class _AddTaskButton extends StatefulWidget {
  final VoidCallback onPressed;

  const _AddTaskButton({required this.onPressed});

  @override
  State<_AddTaskButton> createState() => _AddTaskButtonState();
}

class _AddTaskButtonState extends State<_AddTaskButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onPressed,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          height: 46,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          decoration: BoxDecoration(
            gradient: kPrimaryGradient,
            borderRadius: BorderRadius.circular(23),
            boxShadow: [
              BoxShadow(
                color: kPrimary.withValues(alpha: _hovered ? 0.45 : 0.3),
                blurRadius: _hovered ? 18 : 12,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.add_rounded, color: Colors.white, size: 20),
              SizedBox(width: 8),
              Text(
                '添加任务',
                style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600),
              ),
              SizedBox(width: 8),
              Icon(Icons.keyboard_arrow_down_rounded, color: Colors.white70, size: 18),
            ],
          ),
        ),
      ),
    );
  }
}

class _IconAction extends StatefulWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  const _IconAction({required this.icon, required this.tooltip, required this.onTap});

  @override
  State<_IconAction> createState() => _IconActionState();
}

class _IconActionState extends State<_IconAction> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: widget.tooltip,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: GestureDetector(
          onTap: widget.onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: _hovered ? kSurface : Colors.transparent,
              shape: BoxShape.circle,
              border: Border.all(color: _hovered ? kBorder : Colors.transparent),
            ),
            child: Icon(widget.icon, color: kTextSecondary, size: 20),
          ),
        ),
      ),
    );
  }
}

class _UserChip extends StatefulWidget {
  final VoidCallback onTap;

  const _UserChip({required this.onTap});

  @override
  State<_UserChip> createState() => _UserChipState();
}

class _UserChipState extends State<_UserChip> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: _hovered ? kSurface : Colors.transparent,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: _hovered ? kBorder : Colors.transparent),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF9CD0FF), Color(0xFF3FD68A)],
                  ),
                ),
                child: const Icon(Icons.person_rounded, color: Colors.white, size: 18),
              ),
              const SizedBox(width: 8),
              const Text('个人', style: TextStyle(color: kText, fontSize: 13, fontWeight: FontWeight.w500)),
              const Icon(Icons.keyboard_arrow_down_rounded, color: kTextSecondary, size: 18),
            ],
          ),
        ),
      ),
    );
  }
}
