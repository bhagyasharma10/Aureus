import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../shared/providers/academic_provider.dart';
import '../controllers/academic_controller.dart';

class AcademicEventFormDialog extends ConsumerStatefulWidget {
  const AcademicEventFormDialog({super.key, this.event});

  final AcademicEvent? event;

  static Future<void> show(BuildContext context, {AcademicEvent? event}) {
    return showDialog(
      context: context,
      builder: (_) => AcademicEventFormDialog(event: event),
    );
  }

  @override
  ConsumerState<AcademicEventFormDialog> createState() =>
      _AcademicEventFormDialogState();
}

class _AcademicEventFormDialogState
    extends ConsumerState<AcademicEventFormDialog> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _titleController;
  late final TextEditingController _locationController;

  String? _courseId;
  String _type = 'LECTURE';
  DateTime _startTime = DateTime.now();
  DateTime? _endTime;
  bool _saving = false;

  bool get _isEditing => widget.event != null;

  @override
  void initState() {
    super.initState();

    final event = widget.event;

    _titleController = TextEditingController(text: event?.title ?? '');
    _locationController = TextEditingController(text: event?.location ?? '');

    _courseId = event?.courseId;
    _type = event?.type ?? 'LECTURE';
    _startTime = event?.startTime ?? DateTime.now();
    _endTime = event?.endTime;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  Future<DateTime?> _pickDateTime(DateTime initial) async {
    final date = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (date == null) return null;
    if (!mounted) return null;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initial),
    );

    if (time == null) return date;

    return DateTime(date.year, date.month, date.day, time.hour, time.minute);
  }

  Future<void> _pickStart() async {
    final picked = await _pickDateTime(_startTime);
    if (picked != null) setState(() => _startTime = picked);
  }

  Future<void> _pickEnd() async {
    final picked = await _pickDateTime(_endTime ?? _startTime);
    if (picked != null) setState(() => _endTime = picked);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);

    final controller = ref.read(academicControllerProvider);

    if (_isEditing) {
      await controller.updateAcademicEvent(
        event: widget.event!,
        title: _titleController.text,
        courseId: _courseId,
        type: _type,
        startTime: _startTime,
        endTime: _endTime,
        location: _locationController.text,
      );
    } else {
      await controller.createAcademicEvent(
        title: _titleController.text,
        courseId: _courseId,
        type: _type,
        startTime: _startTime,
        endTime: _endTime,
        location: _locationController.text,
      );
    }

    if (!mounted) return;
    Navigator.pop(context);
  }

  String _formatDateTime(DateTime dt) {
    return '${dt.day}/${dt.month}/${dt.year} '
        '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final coursesAsync = ref.watch(coursesProvider);

    return AlertDialog(
      title: Text(_isEditing ? 'Edit Event' : 'New Academic Event'),
      content: SizedBox(
        width: 460,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextFormField(
                  controller: _titleController,
                  decoration: const InputDecoration(labelText: 'Title'),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Enter a title';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  initialValue: _type,
                  decoration: const InputDecoration(labelText: 'Type'),
                  items: academicEventTypes
                      .map(
                        (type) => DropdownMenuItem(
                          value: type,
                          child: Text(type.replaceAll('_', ' ')),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value != null) setState(() => _type = value);
                  },
                ),
                const SizedBox(height: 16),
                coursesAsync.when(
                  data: (courses) {
                    return DropdownButtonFormField<String?>(
                      initialValue: _courseId,
                      decoration: const InputDecoration(
                        labelText: 'Course (optional)',
                      ),
                      items: [
                        const DropdownMenuItem<String?>(
                          value: null,
                          child: Text('None'),
                        ),
                        ...courses.map(
                          (course) => DropdownMenuItem<String?>(
                            value: course.id,
                            child: Text(course.name),
                          ),
                        ),
                      ],
                      onChanged: (value) => setState(() => _courseId = value),
                    );
                  },
                  loading: () => const LinearProgressIndicator(minHeight: 2),
                  error: (_, _) => const Text('Unable to load courses.'),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _saving ? null : _pickStart,
                        icon: const Icon(Icons.schedule),
                        label: Text(_formatDateTime(_startTime)),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _saving ? null : _pickEnd,
                        icon: const Icon(Icons.schedule_outlined),
                        label: Text(
                          _endTime == null
                              ? 'Set end time (optional)'
                              : _formatDateTime(_endTime!),
                        ),
                      ),
                    ),
                    if (_endTime != null)
                      IconButton(
                        onPressed: () => setState(() => _endTime = null),
                        icon: const Icon(Icons.clear),
                        tooltip: 'Clear end time',
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _locationController,
                  decoration: const InputDecoration(
                    labelText: 'Location (optional)',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _saving ? null : _save,
          child: Text(_isEditing ? 'Update' : 'Create'),
        ),
      ],
    );
  }
}