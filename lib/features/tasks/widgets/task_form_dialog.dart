import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../controllers/task_controller.dart';

class TaskFormDialog extends ConsumerStatefulWidget {
  const TaskFormDialog({
    super.key,
    this.task,
  });

  final Task? task;

  static Future<void> show(
    BuildContext context, {
    Task? task,
  }) {
    return showDialog(
      context: context,
      builder: (_) => TaskFormDialog(task: task),
    );
  }

  @override
  ConsumerState<TaskFormDialog> createState() =>
      _TaskFormDialogState();
}

class _TaskFormDialogState
    extends ConsumerState<TaskFormDialog> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _categoryController;

  DateTime? _dueDate;

  bool _saving = false;

  bool get _isEditing => widget.task != null;

  @override
  void initState() {
    super.initState();

    final task = widget.task;

    _titleController = TextEditingController(
      text: task?.title ?? '',
    );

    _descriptionController = TextEditingController(
      text: task?.description ?? '',
    );

    _categoryController = TextEditingController(
      text: task?.category ?? 'General',
    );

    _dueDate = task?.dueDate;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _categoryController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? DateTime.now(),
      firstDate: DateTime(2024),
      lastDate: DateTime(2100),
    );

    if (selected == null) return;

    setState(() {
      _dueDate = selected;
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _saving = true;
    });

    final description =
        _descriptionController.text.trim().isEmpty
            ? null
            : _descriptionController.text.trim();

    if (_isEditing) {
      await ref.read(taskControllerProvider).updateTask(
            task: widget.task!,
            title: _titleController.text,
            description: description,
            category: _categoryController.text.trim(),
            dueDate: _dueDate,
          );
    } else {
      await ref.read(taskControllerProvider).createTask(
            title: _titleController.text,
            description: description,
            category: _categoryController.text.trim(),
            dueDate: _dueDate,
          );
    }

    if (!mounted) return;

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        _isEditing ? 'Edit Task' : 'New Task',
      ),
      content: SizedBox(
        width: 450,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _titleController,
                  decoration: const InputDecoration(
                    labelText: 'Title',
                  ),
                  validator: (value) {
                    if (value == null ||
                        value.trim().isEmpty) {
                      return 'Enter a title';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 16),

                TextFormField(
                  controller: _descriptionController,
                  decoration: const InputDecoration(
                    labelText: 'Description',
                  ),
                  maxLines: 3,
                ),

                const SizedBox(height: 16),

                TextFormField(
                  controller: _categoryController,
                  decoration: const InputDecoration(
                    labelText: 'Category',
                  ),                ),

                const SizedBox(height: 16),

                FilledButton.icon(
                  onPressed: _saving ? null : _pickDate,
                  icon: const Icon(Icons.calendar_today),
                  label: Text(
                    _dueDate == null
                        ? 'Pick Due Date'
                        : _dueDate!
                            .toLocal()
                            .toString()
                            .split(' ')
                            .first,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving
              ? null
              : () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _saving ? null : _save,
          child: Text(
            _isEditing ? 'Update' : 'Create',
          ),
        ),
      ],
    );
  }
}