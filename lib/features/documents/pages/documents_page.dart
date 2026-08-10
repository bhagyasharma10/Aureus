import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/theme/design_tokens/app_spacing.dart';
import '../../../shared/providers/folder_provider.dart';
import '../../../shared/providers/preference_provider.dart';
import '../../../shared/utils/compact_layout.dart';
import '../../dashboard/widgets/aureus_header.dart';
import '../components/document_list.dart';
import '../components/documents_toolbar.dart';
import '../components/folder_list.dart';
import '../controllers/documents_controller.dart';
import '../widgets/folder_form_dialog.dart';
import '../widgets/move_document_dialog.dart';
import '../widgets/rename_document_dialog.dart';

class DocumentsPage extends ConsumerWidget {
  const DocumentsPage({super.key});

  Future<void> _open(BuildContext context, WidgetRef ref, Attachment a) async {
    try {
      await ref.read(documentsControllerProvider).openDocument(a);
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Unable to open document: $error')),
        );
      }
    }
  }

  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    Attachment attachment,
  ) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Delete Document'),
          content: Text(
            'Delete "${attachment.fileName}"?\n\n'
            'This removes both the record and the stored file copy. '
            'This action cannot be undone.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirm != true) return;

    try {
      await ref.read(documentsControllerProvider).deleteDocument(attachment);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Document deleted')),
        );
      }
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Unable to delete document: $error')),
        );
      }
    }
  }

  Future<void> _deleteFolder(
    BuildContext context,
    WidgetRef ref,
    Folder folder,
  ) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Delete Folder'),
          content: Text(
            'Delete "${folder.name}"?\n\n'
            'Documents inside will move back to All Documents -- nothing '
            'is deleted.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirm != true) return;

    await ref.read(documentsControllerProvider).deleteFolder(folder);
  }

  Future<void> _upload(BuildContext context, WidgetRef ref) async {
    try {
      final uploaded =
          await ref.read(documentsControllerProvider).pickAndUpload();

      if (!context.mounted) return;

      if (uploaded) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Document uploaded')),
        );
      }
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Unable to upload document: $error')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final documents = ref.watch(filteredDocumentsProvider);
    final foldersAsync = ref.watch(foldersProvider);
    final selectedFolderId = ref.watch(selectedFolderProvider);
    final compactMode = ref.watch(compactModeProvider);

    return Scaffold(
      appBar: AureusHeader(
        title: 'Documents',
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: FilledButton.icon(
              onPressed: () => _upload(context, ref),
              icon: const Icon(Icons.upload_file_outlined),
              label: const Text('Upload Document'),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: pagePadding(compact: compactMode),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 900;

            final folderPanel = foldersAsync.when(
              data: (folders) => FolderList(
                folders: folders,
                selectedFolderId: selectedFolderId,
                onSelect: (id) =>
                    ref.read(selectedFolderProvider.notifier).select(id),
                onRename: (folder) =>
                    FolderFormDialog.show(context, folder: folder),
                onDelete: (folder) => _deleteFolder(context, ref, folder),
                onCreate: () => FolderFormDialog.show(context),
              ),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) => Center(child: Text(error.toString())),
            );

            final documentsPanel = Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const DocumentsToolbar(),
                const SizedBox(height: AppSpacing.md),
                Expanded(
                  child: DocumentList(
                    documents: documents,
                    onOpen: (a) => _open(context, ref, a),
                    onRename: (a) => RenameDocumentDialog.show(context, a),
                    onMove: (a) => MoveDocumentDialog.show(context, a),
                    onDelete: (a) => _delete(context, ref, a),
                  ),
                ),
              ],
            );

            if (!isWide) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  folderPanel,
                  const SizedBox(height: AppSpacing.lg),
                  Expanded(child: documentsPanel),
                ],
              );
            }

            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 260,
                  child: SingleChildScrollView(child: folderPanel),
                ),
                const SizedBox(width: AppSpacing.lg),
                Expanded(child: documentsPanel),
              ],
            );
          },
        ),
      ),
    );
  }
}