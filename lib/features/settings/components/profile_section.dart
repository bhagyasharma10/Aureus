import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/design_tokens/app_colors.dart';
import '../../../core/theme/design_tokens/app_spacing.dart';
import '../../../shared/providers/preference_provider.dart';
import '../controllers/profile_controller.dart';

/// Profile card (Chat 11, revised same chat per user feedback).
///
/// Two changes from the first pass:
/// - Name is a static Text with a small pencil icon by default. Tapping
///   it swaps in a borderless, autofocused TextField inline -- no
///   dialog, and no underline sitting on screen the rest of the time.
/// - Photo actions live behind one tap on the avatar itself (a bottom
///   sheet), not two buttons that were always visible beneath the name.
class ProfileSection extends ConsumerStatefulWidget {
  const ProfileSection({super.key});

  @override
  ConsumerState<ProfileSection> createState() => _ProfileSectionState();
}

class _ProfileSectionState extends ConsumerState<ProfileSection> {
  late final TextEditingController _nameController;
  final _nameFocusNode = FocusNode();
  bool _editingName = false;

  @override
  void initState() {
    super.initState();
    _nameController =
        TextEditingController(text: ref.read(profileNameProvider));

    _nameFocusNode.addListener(() {
      if (!_nameFocusNode.hasFocus && _editingName) {
        _commitName();
      }
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _nameFocusNode.dispose();
    super.dispose();
  }

  void _startEditing() {
    setState(() => _editingName = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _nameFocusNode.requestFocus();
    });
  }

  void _commitName() {
    ref.read(profileControllerProvider).setDisplayName(_nameController.text);
    setState(() => _editingName = false);
  }

  Future<void> _openPhotoSheet() async {
    final hasPhoto = ref.read(profilePhotoPathProvider) != null;

    await showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.photo_camera_outlined),
                title: Text(hasPhoto ? 'Change Photo' : 'Add Photo'),
                onTap: () async {
                  Navigator.pop(sheetContext);
                  try {
                    await ref.read(profileControllerProvider).pickPhoto();
                  } catch (error) {
                    if (!mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Unable to update photo: $error'),
                      ),
                    );
                  }
                },
              ),
              if (hasPhoto)
                ListTile(
                  leading: const Icon(Icons.delete_outline),
                  title: const Text('Remove Photo'),
                  onTap: () async {
                    Navigator.pop(sheetContext);
                    await ref.read(profileControllerProvider).removePhoto();
                  },
                ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final photoPath = ref.watch(profilePhotoPathProvider);
    final profileName = ref.watch(profileNameProvider);
    final hasPhoto = photoPath != null && File(photoPath).existsSync();
    final theme = Theme.of(context);

    return Row(
      children: [
        GestureDetector(
          onTap: _openPhotoSheet,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              CircleAvatar(
                radius: 32,
                backgroundColor: AppColors.primary.withValues(alpha: 0.12),
                backgroundImage: hasPhoto ? FileImage(File(photoPath)) : null,
                child: hasPhoto
                    ? null
                    : const Icon(
                        Icons.person_outline,
                        color: AppColors.primary,
                        size: 32,
                      ),
              ),
              Positioned(
                right: -2,
                bottom: -2,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surface,
                    shape: BoxShape.circle,
                    border: Border.all(color: theme.dividerColor),
                  ),
                  child: const Icon(Icons.camera_alt_outlined, size: 14),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.lg),
        Expanded(
          child: _editingName
              ? TextField(
                  controller: _nameController,
                  focusNode: _nameFocusNode,
                  autofocus: true,
                  decoration: const InputDecoration(
                    isDense: true,
                    border: InputBorder.none,
                    hintText: 'Your name',
                  ),
                  style: theme.textTheme.titleLarge,
                  onSubmitted: (_) => _commitName(),
                )
              : GestureDetector(
                  onTap: _startEditing,
                  behavior: HitTestBehavior.opaque,
                  child: Row(
                    children: [
                      Flexible(
                        child: Text(
                          profileName.isEmpty
                              ? 'Add your name'
                              : profileName,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleLarge?.copyWith(
                            color: profileName.isEmpty
                                ? theme.colorScheme.outline
                                : null,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Icon(
                        Icons.edit_outlined,
                        size: 16,
                        color: theme.colorScheme.outline,
                      ),
                    ],
                  ),
                ),
        ),
      ],
    );
  }
}