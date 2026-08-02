import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/design_tokens/app_colors.dart';
import '../../../core/theme/design_tokens/app_spacing.dart';
import '../../providers/shared_infra_provider.dart';

/// Reusable tag chips + "add tag" affordance for any entity. Reuses the
/// shared Tag entity globally rather than each module inventing its own
/// tagging mechanism (Rule 5). Not yet wired into any dialog in this
/// chat — see Master Plan Section 2/5.
class TagSelector extends ConsumerStatefulWidget {
  const TagSelector({
    super.key,
    required this.entityType,
    required this.entityId,
  });

  final String entityType;
  final String entityId;

  @override
  ConsumerState<TagSelector> createState() => _TagSelectorState();
}

class _TagSelectorState extends ConsumerState<TagSelector> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  ({String entityType, String entityId}) get _key =>
      (entityType: widget.entityType, entityId: widget.entityId);

  Future<void> _add([String? name]) async {
    final text = name ?? _controller.text;
    if (text.trim().isEmpty) return;

    await ref.read(sharedInfraControllerProvider).addTag(
          entityType: widget.entityType,
          entityId: widget.entityId,
          tagName: text,
        );

    _controller.clear();
  }

  Future<void> _remove(String tagId) async {
    await ref.read(sharedInfraControllerProvider).removeTag(
          entityType: widget.entityType,
          entityId: widget.entityId,
          tagId: tagId,
        );
  }

  @override
  Widget build(BuildContext context) {
    final entityTagsAsync = ref.watch(entityTagsProvider(_key));
    final allTagsAsync = ref.watch(allTagsProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Tags', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: AppSpacing.sm),
        entityTagsAsync.when(
          data: (tags) {
            if (tags.isEmpty) {
              return const Padding(
                padding: EdgeInsets.only(bottom: AppSpacing.xs),
                child: Text('No tags yet.'),
              );
            }

            return Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: tags
                  .map(
                    (tag) => Chip(
                      label: Text(tag.name),
                      backgroundColor:
                          AppColors.primary.withValues(alpha: 0.12),
                      onDeleted: () => _remove(tag.id),
                    ),
                  )
                  .toList(),
            );
          },
          loading: () => const LinearProgressIndicator(minHeight: 2),
          error: (_, _) => const Text('Unable to load tags.'),
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            Expanded(
              child: allTagsAsync.when(
                data: (allTags) {
                  return Autocomplete<String>(
                    optionsBuilder: (value) {
                      if (value.text.isEmpty) {
                        return const Iterable<String>.empty();
                      }
                      return allTags
                          .map((t) => t.name)
                          .where((name) => name
                              .toLowerCase()
                              .contains(value.text.toLowerCase()));
                    },
                    onSelected: _add,
                    fieldViewBuilder:
                        (context, controller, focusNode, onSubmitted) {
                      return TextField(
                        controller: controller,
                        focusNode: focusNode,
                        decoration: const InputDecoration(
                          hintText: 'Add a tag...',
                        ),
                        onSubmitted: (value) {
                          _add(value);
                          controller.clear();
                        },
                      );
                    },
                  );
                },
                loading: () => const TextField(
                  enabled: false,
                  decoration: InputDecoration(hintText: 'Loading tags...'),
                ),
                error: (_, _) => TextField(
                  controller: _controller,
                  decoration: const InputDecoration(hintText: 'Add a tag...'),
                  onSubmitted: (value) => _add(value),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}