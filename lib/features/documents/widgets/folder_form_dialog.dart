import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../controllers/documents_controller.dart';

class FolderFormDialog extends ConsumerStatefulWidget {
  const FolderFormDialog({super.key, this.folder});

  final Folder? folder;

  static Future<void> show(BuildContext context, {Folder? folder}) {
    return showDialog(
      context: context,
      builder: (_) => FolderFormDialog(folder: folder),
    );
  }

  @override
  ConsumerState<FolderFormDialog> createState() => _FolderFormDialogState();
}

class _FolderFormDialogState extends ConsumerState<FolderFormDialog> {
  late final TextEditingController _controller;
  bool _saving = false;

  bool get _isEditing => widget.folder != null;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.folder?.name ?? '');
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _controller.text.trim();
    if (name.isEmpty) return;

    setState(() => _saving = true);

    final controller = ref.read(documentsControllerProvider);

    if (_isEditing) {
      await controller.renameFolder(folder: widget.folder!, newName: name);
    } else {
      await controller.createFolder(name);
    }

    if (!mounted) return;
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(_isEditing ? 'Rename Folder' : 'New Folder'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        decoration: const InputDecoration(labelText: 'Folder name'),
        onSubmitted: (_) => _save(),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _saving ? null : _save,
          child: Text(_isEditing ? 'Save' : 'Create'),
        ),
      ],
    );
  }
}