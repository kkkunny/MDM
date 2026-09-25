import 'package:flutter/material.dart';
import 'package:mdm/apis/mdm/task.dart';
import 'package:mdm/configs/theme.dart';
import 'package:mdm/models/vo/task.pb.dart';
import 'package:mdm/providers/task_provider.dart';
import 'package:mdm/widgets/add_task_dialog.dart';
import 'package:mdm/widgets/filter_bar.dart';
import 'package:mdm/widgets/sidebar.dart';
import 'package:mdm/widgets/stats_overview_card.dart';
import 'package:mdm/widgets/status_footer.dart';
import 'package:mdm/widgets/task_board.dart';
import 'package:mdm/widgets/top_bar.dart';
import 'package:provider/provider.dart';

class OverallPage extends StatefulWidget {
  const OverallPage({super.key});

  @override
  State<OverallPage> createState() => _OverallPageState();
}

class _OverallPageState extends State<OverallPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TaskProvider>().initialize();
    });
  }

  void _showAddTaskDialog() {
    showDialog(
      context: context,
      builder: (context) => AddTaskDialog(
        action: (AddTaskData data) async {
          try {
            await createTask(CreateTaskRequest(
              links: data.links,
              name: data.taskName,
              category: data.category,
            ));
          } catch (e) {
            if (!mounted) return;
            ScaffoldMessenger.of(this.context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(content: Text('添加任务失败：$e')));
          }
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBackground,
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Sidebar(),
          Expanded(
            child: Consumer<TaskProvider>(
              builder: (context, provider, _) {
                return Column(
                  children: [
                    TopBar(
                      onSearchChanged: provider.setSearchQuery,
                      onAddTask: _showAddTaskDialog,
                    ),
                    Expanded(child: _buildContent(provider)),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(TaskProvider provider) {
    if (provider.isLoading) {
      return const Center(child: CircularProgressIndicator(color: kPrimary));
    }
    if (provider.error != null && provider.totalCount == 0) {
      return _buildError(provider);
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final content = Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              StatsOverviewCard(stats: provider.overview),
              const SizedBox(height: 16),
              const FilterBar(),
              const SizedBox(height: 16),
              const Expanded(
                child: Row(
                  children: [
                    Expanded(child: TaskBoard(download: true)),
                    SizedBox(width: 16),
                    Expanded(child: TaskBoard(download: false)),
                  ],
                ),
              ),
              const StatusFooter(),
            ],
          ),
        );
        if (constraints.maxWidth < 1140) {
          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SizedBox(width: 1140, height: constraints.maxHeight, child: content),
          );
        }
        return content;
      },
    );
  }

  Widget _buildError(TaskProvider provider) {
    final message = provider.error ?? '';
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.cloud_off_rounded, size: 52, color: kNeutral.withValues(alpha: 0.6)),
          const SizedBox(height: 16),
          const Text(
            '连接服务失败',
            style: TextStyle(color: kText, fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: Text(
              message.length > 120 ? '${message.substring(0, 120)}…' : message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: kTextSecondary, fontSize: 12),
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: provider.retry,
            icon: const Icon(Icons.refresh_rounded, size: 18),
            label: const Text('重试'),
          ),
        ],
      ),
    );
  }
}
