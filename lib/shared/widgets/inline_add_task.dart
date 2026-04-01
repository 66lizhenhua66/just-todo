import 'package:flutter/material.dart';

/// Microsoft To Do 风格的底部内联添加任务组件
class InlineAddTask extends StatefulWidget {
  final String hintText;
  final void Function(String text) onSubmitted;

  const InlineAddTask({
    super.key,
    this.hintText = '添加任务',
    required this.onSubmitted,
  });

  @override
  State<InlineAddTask> createState() => _InlineAddTaskState();
}

class _InlineAddTaskState extends State<InlineAddTask> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();
  bool _isExpanded = false;

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isExpanded) {
      return Container(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          border: Border(top: BorderSide(color: Theme.of(context).dividerColor)),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        child: Row(
          children: [
            const Icon(Icons.add, color: Colors.blue),
            const SizedBox(width: 12),
            Expanded(
              child: TextField(
                controller: _controller,
                focusNode: _focusNode,
                autofocus: true,
                decoration: InputDecoration(
                  hintText: widget.hintText,
                  border: InputBorder.none,
                ),
                onSubmitted: (_) => _submit(),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.close),
              onPressed: () {
                _controller.clear();
                setState(() => _isExpanded = false);
              },
            ),
          ],
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: Theme.of(context).dividerColor)),
      ),
      child: ListTile(
        leading: const Icon(Icons.add, color: Colors.blue),
        title: Text(widget.hintText, style: const TextStyle(color: Colors.blue)),
        onTap: () {
          setState(() => _isExpanded = true);
          Future.microtask(() => _focusNode.requestFocus());
        },
      ),
    );
  }

  void _submit() {
    final text = _controller.text.trim();
    if (text.isNotEmpty) {
      widget.onSubmitted(text);
    }
    _controller.clear();
    _focusNode.requestFocus();
  }
}
