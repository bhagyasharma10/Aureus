import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../controllers/documents_controller.dart';

class RenameDocumentDialog extends ConsumerStatefulWidget {
  const RenameDocumentDialog({super.key, required this.attachment});

  final Attachment attachment;

  static Future<void> show(BuildContext context, Attachment attachment) {
    return showDialog(
      context: context,
      builder: (_) => RenameDocumentDialog(attachment: attachment),
    );
  }

  @override
  ConsumerState<RenameDocumentDialog> createState() =>
      _RenameDocumentDialogState();
}

class _RenameDocumentDialogState extends ConsumerState<RenameDocumentDialog> {
  late final TextEditingController _controller;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.attachment.fileName);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final newName = _controller.text.trim();
    if (newName.isEmpty) return;

    setState(() => _saving = true);

    try {
      await ref.read(documentsControllerProvider).renameDocument(
            attachment: widget.attachment,
            newName: newName,
          );

      if (!mounted) return;
      Navigator.pop(context);
    } catch (error) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Unable to rename document: $error')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Rename Document'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        decoration: const InputDecoration(labelText: 'File name'),
        onSubmitted: (_) => _save(),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _saving ? null : _save,
          child: const Text('Rename'),
        ),
      ],
    );
  }
}