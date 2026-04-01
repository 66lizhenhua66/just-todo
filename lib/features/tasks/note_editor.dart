import 'package:flutter/material.dart';

class NoteEditor extends StatefulWidget {
  final String? initialNote;
  final ValueChanged<String> onChanged;

  const NoteEditor({super.key, this.initialNote, required this.onChanged});

  @override
  State<NoteEditor> createState() => _NoteEditorState();
}

class _NoteEditorState extends State<NoteEditor> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialNote ?? '');
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _controller,
      maxLines: null,
      decoration: const InputDecoration(
        hintText: '添加备注...',
        border: InputBorder.none,
      ),
      onChanged: widget.onChanged,
    );
  }
}
