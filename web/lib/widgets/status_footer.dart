import 'package:flutter/material.dart';
import 'package:mdm/configs/app_info.dart';
import 'package:mdm/configs/theme.dart';
import 'package:mdm/providers/task_provider.dart';
import 'package:provider/provider.dart';

class StatusFooter extends StatelessWidget {
  const StatusFooter({super.key});

  @override
  Widget build(BuildContext context) {
    final connected = context.select<TaskProvider, bool>((provider) => provider.isConnected);
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 12, 4, 16),
      child: Row(
        children: [
          Expanded(
            child: Row(
              children: [
                const Flexible(
                  child: _Hint(
                    icon: Icons.info_outline_rounded,
                    text: '自动管理：下载完成后自动迁移文件并添加到 qBittorrent 做种',
                  ),
                ),
                const SizedBox(width: 22),
                const Flexible(
                  child: _Hint(
                    icon: Icons.download_rounded,
                    text: '多条备选链接：当前链接超时或阻塞时自动切换下一条',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(
              color: connected ? kSuccess : kError,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            connected ? '服务运行正常' : '服务已断联',
            style: const TextStyle(color: kTextSecondary, fontSize: 12),
          ),
          const SizedBox(width: 14),
          const Text(kAppVersion, style: TextStyle(color: kTextSecondary, fontSize: 12)),
        ],
      ),
    );
  }
}

class _Hint extends StatelessWidget {
  final IconData icon;
  final String text;

  const _Hint({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: kTextSecondary),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: kTextSecondary, fontSize: 12),
          ),
        ),
      ],
    );
  }
}
