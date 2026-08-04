import 'package:flutter/material.dart';

import '../../../core/database/app_database.dart';
import '../../../core/theme/design_tokens/app_spacing.dart';
import 'document_card.dart';

class DocumentList extends StatelessWidget {
  const DocumentList({
    super.key,
    required this.documents,
    required this.onOpen,
    required this.onRename,
    required this.onMove,
    required this.onDelete,
  });

  final List<Attachment> documents;
  final ValueChanged<Attachment> onOpen;
  final ValueChanged<Attachment> onRename;
  final ValueChanged<Attachment> onMove;
  final ValueChanged<Attachment> onDelete;

  @override
  Widget build(BuildContext context) {
    if (documents.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.folder_open_outlined, size: 72),
            SizedBox(height: AppSpacing.sm),
            Text(
              'No documents here',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            SizedBox(height: AppSpacing.xxs),
            Text('Upload a document or clear your search/filter.'),
          ],
        ),
      );
    }

    return ListView.separated(
      itemCount: documents.length,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
      itemBuilder: (context, index) {
        final document = documents[index];
        return DocumentCard(
          attachment: document,
          onOpen: () => onOpen(document),
          onRename: () => onRename(document),
          onMove: () => onMove(document),
          onDelete: () => onDelete(document),
        );
      },
    );
  }
}