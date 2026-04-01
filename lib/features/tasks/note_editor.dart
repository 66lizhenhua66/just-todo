import 'package:flutter/material.dart';
import 'package:flutter_quill/flutter_quill.dart' as quill;

class NoteEditor extends StatefulWidget {
  final String? initialNote;
  final ValueChanged<String> onChanged;

  const NoteEditor({super.key, this.initialNote, required this.onChanged});

  @override
  State<NoteEditor> createState() => _NoteEditorState();
}

class _NoteEditorState extends State<NoteEditor> {
  late final quill.QuillController _controller;

  @override
  void initState() {
    super.initState();
    _controller = quill.QuillController.basic();
    // 后续从 widget.initialNote 加载
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        quill.QuillToolbar.simple(
          configurations: quill.QuillSimpleToolbarConfigurations(
            controller: _controller,
          ),
        ),
        const SizedBox(height: 8),
        quill.QuillEditor.basic(
          configurations: quill.QuillEditorConfigurations(
            controller: _controller,
          ),
        ),
      ],
    );
  }
}
