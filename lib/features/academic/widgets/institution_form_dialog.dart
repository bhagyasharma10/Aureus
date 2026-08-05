import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../controllers/academic_controller.dart';

class InstitutionFormDialog extends ConsumerStatefulWidget {
  const InstitutionFormDialog({super.key, this.institution});

  final Institution? institution;

  static Future<void> show(BuildContext context, {Institution? institution}) {
    return showDialog(
      context: context,
      builder: (_) => InstitutionFormDialog(institution: institution),
    );
  }

  @override
  ConsumerState<InstitutionFormDialog> createState() =>
      _InstitutionFormDialogState();
}

class _InstitutionFormDialogState
    extends ConsumerState<InstitutionFormDialog> {
  late final TextEditingController _controller;
  bool _saving = false;

  bool get _isEditing => widget.institution != null;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.institution?.name ?? '');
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

    final controller = ref.read(academicControllerProvider);

    if (_isEditing) {
      await controller.renameInstitution(
        institution: widget.institution!,
        newName: name,
      );
    } else {
      await controller.createInstitution(name);
    }

    if (!mounted) return;
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(_isEditing ? 'Rename Institution' : 'New Institution'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        decoration: const InputDecoration(
          labelText: 'Institution name',
          hintText: 'e.g. LUT University',
        ),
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