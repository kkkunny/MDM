import 'package:flutter/material.dart';
import 'package:mdm/configs/theme.dart';
import 'package:mdm/providers/task_provider.dart';
import 'package:mdm/widgets/task_card.dart';
import 'package:provider/provider.dart';

class TaskBoard extends StatelessWidget {
  final bool download;

  const TaskBoard({super.key, required this.download});

  @override
  Widget build(BuildContext context) {
    return Consumer<TaskProvider>(
      builder: (context, provider, _) {
        final tasks = download ? provider.downloadTasks : provider.uploadTasks;
        final filter = provider.filterOf(download: download);
        return Container(
          decoration: BoxDecoration(
            color: kSurface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: kBorder),
            boxShadow: kCardShadow,
          ),
          child: Column(
            children: [
              _buildHeader(provider, filter),
              Container(height: 1, color: kBorder),
              Expanded(
                child: tasks.isEmpty
                    ? _buildEmpty(provider, filter)
                    : ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: tasks.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (context, index) => TaskCard(task: tasks[index]),
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeader(TaskProvider provider, TaskStatusFilter? filter) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 14),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              gradient: kPrimaryGradient,
              borderRadius: BorderRadius.circular(10),
              boxShadow: [BoxShadow(color: kPrimary.withValues(alpha: 0.28), blurRadius: 10, offset: const Offset(0, 4))],
            ),
            child: Icon(
              download ? Icons.bolt_rounded : Icons.upload_rounded,
              color: Colors.white,
              size: 18,
            ),
          ),
          const SizedBox(width: 10),
          Text(
            download ? '下载任务' : '上传任务',
            style: const TextStyle(color: kText, fontSize: 16, fontWeight: FontWeight.w600),
          ),
          if (filter != null) ...[
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: kPrimary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                filter.labelFor(download: download),
                style: const TextStyle(color: kPrimary, fontSize: 11, fontWeight: FontWeight.w600),
              ),
            ),
          ],
          const Spacer(),
          Text(
            '${provider.countOf(download: download)} 个任务',
            style: const TextStyle(color: kTextSecondary, fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget _buildEmpty(TaskProvider provider, TaskStatusFilter? filter) {
    final String message;
    if (provider.searchQuery.trim().isNotEmpty) {
      message = '未找到匹配的任务';
    } else if (filter != null) {
      message = '该状态下暂无任务';
    } else {
      message = download ? '暂无下载任务' : '暂无上传任务';
    }

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            download ? Icons.cloud_download_outlined : Icons.cloud_upload_outlined,
            size: 52,
            color: kNeutral.withValues(alpha: 0.5),
          ),
          const SizedBox(height: 14),
          Text(message, style: const TextStyle(color: kTextSecondary, fontSize: 14)),
        ],
      ),
    );
  }
}
