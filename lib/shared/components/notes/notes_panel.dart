import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/design_tokens/app_spacing.dart';
import '../../providers/shared_infra_provider.dart';

/// Reusable "Notes" section for any entity (Task, Transaction, ...).
/// Consumes the shared Note entity — no module should embed its own
/// note field/UI once this exists (Rule 5). Not yet wired into any
/// dialog in this chat (Finance's Transaction still has its own
/// plain-text `note` column) — see Master Plan Section 2/5.
class NotesPanel extends ConsumerStatefulWidget {
  const NotesPanel({
    super.key,
    required this.entityType,
    required this.entityId,
  });

  final String entityType;
  final String entityId;

  @override
  ConsumerState<NotesPanel> createState() => _NotesPanelState();
}

class _NotesPanelState extends ConsumerState<NotesPanel> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  ({String entityType, String entityId}) get _key =>
      (entityType: widget.entityType, entityId: widget.entityId);

  Future<void> _add() async {
    final text = _controller.text;
    if (text.trim().isEmpty) return;

    await ref.read(sharedInfraControllerProvider).addNote(
          entityType: widget.entityType,
          entityId: widget.entityId,
          content: text,
        );

    _controller.clear();
  }

  Future<void> _delete(String noteId) async {
    await ref.read(sharedInfraControllerProvider).deleteNote(
          entityType: widget.entityType,
          entityId: widget.entityId,
          noteId: noteId,
        );
  }

  @override
  Widget build(BuildContext context) {
    final notesAsync = ref.watch(entityNotesProvider(_key));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Notes', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _controller,
                decoration: const InputDecoration(hintText: 'Add a note...'),
                minLines: 1,
                maxLines: 3,
                onSubmitted: (_) => _add(),
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            IconButton(
              onPressed: _add,
              icon: const Icon(Icons.add_circle_outline),
              tooltip: 'Add note',
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        notesAsync.when(
          data: (notes) {
            if (notes.isEmpty) {
              return const Padding(
                padding: EdgeInsets.symmetric(vertical: AppSpacing.xs),
                child: Text('No notes yet.'),
              );
            }

            return Column(
              children: notes
                  .map(
                    (note) => Card(
                      margin: const EdgeInsets.only(bottom: AppSpacing.xs),
                      child: ListTile(
                        dense: true,
                        title: Text(note.content),
                        subtitle: Text(
                          '${note.createdAt.day}/${note.createdAt.month}/${note.createdAt.year}',
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete_outline),
                          tooltip: 'Delete note',
                          onPressed: () => _delete(note.id),
                        ),
                      ),
                    ),
                  )
                  .toList(),
            );
          },
          loading: () => const Padding(
            padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
            child: LinearProgressIndicator(minHeight: 2),
          ),
          error: (_, _) => const Text('Unable to load notes.'),
        ),
      ],
    );
  }
}