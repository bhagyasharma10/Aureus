import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../shared/providers/folder_provider.dart';
import '../controllers/documents_controller.dart';

class MoveDocumentDialog extends ConsumerWidget {
  const MoveDocumentDialog({super.key, required this.attachment});

  final Attachment attachment;

  static Future<void> show(BuildContext context, Attachment attachment) {
    return showDialog(
      context: context,
      builder: (_) => MoveDocumentDialog(attachment: attachment),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final foldersAsync = ref.watch(foldersProvider);

    return AlertDialog(
      title: const Text('Move to Folder'),
      content: SizedBox(
        width: 360,
        height: 300,
        child: foldersAsync.when(
          data: (folders) {
            return ListView(
              shrinkWrap: true,
              children: [
                ListTile(
                  leading: const Icon(Icons.all_inbox_outlined),
                  title: const Text('All Documents (no folder)'),
                  selected: attachment.folderId == null,
                  onTap: () async {
                    await ref.read(documentsControllerProvider).moveDocument(
                          attachment: attachment,
                          folderId: null,
                        );
                    if (context.mounted) Navigator.pop(context);
                  },
                ),
                ...folders.map(
                  (folder) => ListTile(
                    leading: const Icon(Icons.folder_outlined),
                    title: Text(folder.name),
                    selected: attachment.folderId == folder.id,
                    onTap: () async {
                      await ref
                          .read(documentsControllerProvider)
                          .moveDocument(
                            attachment: attachment,
                            folderId: folder.id,
                          );
                      if (context.mounted) Navigator.pop(context);
                    },
                  ),
                ),
                if (folders.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(16),
                    child: Text('No folders yet â€” create one first.'),
                  ),
              ],
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => Text(error.toString()),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
      ],
    );
  }
}