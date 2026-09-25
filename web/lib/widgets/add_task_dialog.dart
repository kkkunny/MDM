import 'package:flutter/material.dart';
import 'package:mdm/configs/theme.dart';
import 'package:mdm/widgets/common/app_button.dart';

class AddTaskData {
  final List<String> links;
  final String taskName;
  final String category;

  AddTaskData(this.links, {this.taskName = '', this.category = ''});
}

class AddTaskDialog extends StatefulWidget {
  final void Function(AddTaskData data)? action;

  const AddTaskDialog({super.key, this.action});

  @override
  State<AddTaskDialog> createState() => _AddTaskDialogState();
}

class _AddTaskDialogState extends State<AddTaskDialog> {
  final _linkCtrls = <TextEditingController>[TextEditingController()];
  final _categoryCtl = TextEditingController();
  final _taskNameCtl = TextEditingController();

  @override
  void dispose() {
    for (final c in _linkCtrls) {
      c.dispose();
    }
    _categoryCtl.dispose();
    _taskNameCtl.dispose();
    super.dispose();
  }

  void _addLinkField() {
    setState(() {
      _linkCtrls.add(TextEditingController());
    });
  }

  void _removeLinkField(int index) {
    setState(() {
      _linkCtrls[index].dispose();
      _linkCtrls.removeAt(index);
    });
  }

  List<String> _getValidLinks() {
    return _linkCtrls.map((c) => c.text.trim()).where((s) => s.isNotEmpty).toList();
  }

  void _submit() {
    final links = _getValidLinks();
    if (links.isEmpty) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text('请至少填写一个下载链接')));
      return;
    }
    widget.action?.call(AddTaskData(links, taskName: _taskNameCtl.text, category: _categoryCtl.text));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: kSurface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: const Row(
        children: [
          Icon(Icons.add_rounded, color: kPrimary, size: 20),
          SizedBox(width: 8),
          Text('添加新任务', style: TextStyle(color: kText)),
        ],
      ),
      content: SizedBox(
        width: 400,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ...List.generate(_linkCtrls.length, (i) {
                final ctl = _linkCtrls[i];
                return Padding(
                  padding: EdgeInsets.only(bottom: i < _linkCtrls.length - 1 ? 8 : 0),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: ctl,
                          style: const TextStyle(color: kText),
                          decoration: InputDecoration(
                            labelText: i == 0 ? '下载链接' : '备选链接 ${i + 1}',
                            hintText: 'https://example.com/file.zip',
                            prefixIcon: const Icon(Icons.link_rounded, color: kTextSecondary, size: 20),
                          ),
                        ),
                      ),
                      if (_linkCtrls.length > 1)
                        SizedBox(
                          width: 32,
                          child: IconButton(
                            icon: const Icon(Icons.close_rounded, color: kTextSecondary, size: 18),
                            onPressed: () => _removeLinkField(i),
                            padding: EdgeInsets.zero,
                          ),
                        ),
                    ],
                  ),
                );
              }),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: _addLinkField,
                  icon: const Icon(Icons.add_rounded, color: kPrimary, size: 18),
                  label: const Text('添加备选链接', style: TextStyle(color: kPrimary, fontSize: 13)),
                  style: TextButton.styleFrom(padding: EdgeInsets.zero),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _categoryCtl,
                style: const TextStyle(color: kText),
                decoration: const InputDecoration(
                  labelText: '类别（可选）',
                  prefixIcon: Icon(Icons.category_rounded, color: kTextSecondary, size: 20),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _taskNameCtl,
                style: const TextStyle(color: kText),
                decoration: const InputDecoration(
                  labelText: '任务名（可选）',
                  prefixIcon: Icon(Icons.edit_rounded, color: kTextSecondary, size: 20),
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('取消', style: TextStyle(color: kTextSecondary)),
        ),
        AppButton.primary(
          text: '下载',
          icon: Icons.download_rounded,
          width: 104,
          height: 42,
          onPressed: _submit,
        ),
      ],
    );
  }
}
