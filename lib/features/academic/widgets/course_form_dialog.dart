import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../shared/providers/academic_provider.dart';
import '../controllers/academic_controller.dart';

class CourseFormDialog extends ConsumerStatefulWidget {
  const CourseFormDialog({super.key, this.course});

  final Course? course;

  static Future<void> show(BuildContext context, {Course? course}) {
    return showDialog(
      context: context,
      builder: (_) => CourseFormDialog(course: course),
    );
  }

  @override
  ConsumerState<CourseFormDialog> createState() => _CourseFormDialogState();
}

class _CourseFormDialogState extends ConsumerState<CourseFormDialog> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _codeController;
  late final TextEditingController _instructorController;
  late final TextEditingController _creditsController;
  late final TextEditingController _resourceUrlController;

  String? _institutionId;
  String? _period;
  bool _saving = false;

  bool get _isEditing => widget.course != null;

  @override
  void initState() {
    super.initState();

    final course = widget.course;

    _nameController = TextEditingController(text: course?.name ?? '');
    _codeController = TextEditingController(text: course?.code ?? '');
    _instructorController =
        TextEditingController(text: course?.instructor ?? '');
    _creditsController = TextEditingController(
      text: course?.credits != null ? course!.credits.toString() : '',
    );
    _resourceUrlController =
        TextEditingController(text: course?.resourceUrl ?? '');

    _institutionId = course?.institutionId;
    _period = course?.period;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _codeController.dispose();
    _instructorController.dispose();
    _creditsController.dispose();
    _resourceUrlController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);

    final controller = ref.read(academicControllerProvider);
    final credits = double.tryParse(_creditsController.text.trim());

    if (_isEditing) {
      await controller.updateCourse(
        course: widget.course!,
        name: _nameController.text,
        institutionId: _institutionId,
        code: _codeController.text,
        instructor: _instructorController.text,
        credits: credits,
        period: _period,
        resourceUrl: _resourceUrlController.text,
      );
    } else {
      await controller.createCourse(
        name: _nameController.text,
        institutionId: _institutionId,
        code: _codeController.text,
        instructor: _instructorController.text,
        credits: credits,
        period: _period,
        resourceUrl: _resourceUrlController.text,
      );
    }

    if (!mounted) return;
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final institutionsAsync = ref.watch(institutionsProvider);

    // Always include the currently-selected period as an option, even
    // if it's custom text not in the suggested list (mirrors the
    // Finance category dropdown's "always include current value" fix).
    final periodOptions = <String>{
      ...suggestedAcademicPeriods,
      if (_period != null && _period!.trim().isNotEmpty) _period!,
    }.toList();

    return AlertDialog(
      title: Text(_isEditing ? 'Edit Course' : 'New Course'),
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
                  controller: _nameController,
                  decoration: const InputDecoration(labelText: 'Course name'),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Enter a course name';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                institutionsAsync.when(
                  data: (institutions) {
                    return DropdownButtonFormField<String?>(
                      initialValue: _institutionId,
                      decoration: const InputDecoration(
                        labelText: 'Institution (optional)',
                      ),
                      items: [
                        const DropdownMenuItem<String?>(
                          value: null,
                          child: Text('None'),
                        ),
                        ...institutions.map(
                          (institution) => DropdownMenuItem<String?>(
                            value: institution.id,
                            child: Text(institution.name),
                          ),
                        ),
                      ],
                      onChanged: (value) =>
                          setState(() => _institutionId = value),
                    );
                  },
                  loading: () => const LinearProgressIndicator(minHeight: 2),
                  error: (_, _) => const Text('Unable to load institutions.'),
                ),
                const SizedBox(height: 16),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _codeController,
                        decoration: const InputDecoration(
                          labelText: 'Course code',
                          hintText: 'e.g. BL10A0100',
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: TextFormField(
                        controller: _creditsController,
                        decoration: const InputDecoration(
                          labelText: 'ECTS Credits',
                        ),
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String?>(
                  initialValue: periodOptions.contains(_period)
                      ? _period
                      : null,
                  decoration: const InputDecoration(
                    labelText: 'Period (optional)',
                  ),
                  items: [
                    const DropdownMenuItem<String?>(
                      value: null,
                      child: Text('Not set'),
                    ),
                    ...periodOptions.map(
                      (period) => DropdownMenuItem<String?>(
                        value: period,
                        child: Text(period),
                      ),
                    ),
                  ],
                  onChanged: (value) => setState(() => _period = value),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _instructorController,
                  decoration: const InputDecoration(labelText: 'Instructor'),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _resourceUrlController,
                  decoration: const InputDecoration(
                    labelText: 'Course site link',
                    hintText: 'Moodle or Peppi URL',
                  ),
                  keyboardType: TextInputType.url,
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