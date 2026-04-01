import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_todo/core/theme/theme_colors.dart';

class ListEditDialog extends ConsumerStatefulWidget {
  final String? initialName;
  final int? initialColor;
  final Future<void> Function(String name, int? color) onSave;

  const ListEditDialog({
    super.key,
    this.initialName,
    this.initialColor,
    required this.onSave,
  });

  @override
  ConsumerState<ListEditDialog> createState() => _ListEditDialogState();
}

class _ListEditDialogState extends ConsumerState<ListEditDialog> {
  late final TextEditingController _controller;
  int? _selectedColor;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialName);
    _selectedColor = widget.initialColor;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.initialName == null ? '新建清单' : '编辑清单'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _controller,
            autofocus: true,
            decoration: const InputDecoration(hintText: '清单名称'),
          ),
          const SizedBox(height: 16),
          Text('主题色', style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: ThemeColors.presets.map((color) {
              final isSelected = _selectedColor == color.value;
              return GestureDetector(
                onTap: () => setState(() => _selectedColor = color.value),
                child: Container(
                  width: 32, height: 32,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                    border: isSelected
                      ? Border.all(color: Colors.white, width: 3)
                      : null,
                    boxShadow: isSelected
                      ? [BoxShadow(color: color.withOpacity(0.4), blurRadius: 4)]
                      : null,
                  ),
                  child: isSelected
                    ? const Icon(Icons.check, color: Colors.white, size: 16)
                    : null,
                ),
              );
            }).toList(),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('取消'),
        ),
        FilledButton(
          onPressed: () async {
            if (_controller.text.trim().isEmpty) return;
            await widget.onSave(_controller.text.trim(), _selectedColor);
            if (mounted) Navigator.pop(context);
          },
          child: const Text('保存'),
        ),
      ],
    );
  }
}
