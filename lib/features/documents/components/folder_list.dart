import 'package:flutter/material.dart';

import '../../../core/database/app_database.dart';
import '../../../core/theme/design_tokens/app_colors.dart';
import '../../../core/theme/design_tokens/app_spacing.dart';

class FolderList extends StatelessWidget {
  const FolderList({
    super.key,
    required this.folders,
    required this.selectedFolderId,
    required this.onSelect,
    required this.onRename,
    required this.onDelete,
    required this.onCreate,
  });

  final List<Folder> folders;
  final String? selectedFolderId;
  final ValueChanged<String?> onSelect;
  final ValueChanged<Folder> onRename;
  final ValueChanged<Folder> onDelete;
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Folders',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            IconButton(
              onPressed: onCreate,
              icon: const Icon(Icons.create_new_folder_outlined),
              tooltip: 'New folder',
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        ListTile(
          selected: selectedFolderId == null,
          selectedTileColor: AppColors.primary.withValues(alpha: 0.08),
          leading: const Icon(Icons.all_inbox_outlined),
          title: const Text('All Documents'),
          onTap: () => onSelect(null),
        ),
        ...folders.map(
          (folder) => ListTile(
            selected: selectedFolderId == folder.id,
            selectedTileColor: AppColors.primary.withValues(alpha: 0.08),
            leading: const Icon(Icons.folder_outlined),
            title: Text(folder.name, overflow: TextOverflow.ellipsis),
            onTap: () => onSelect(folder.id),
            trailing: PopupMenuButton<String>(
              onSelected: (value) {
                switch (value) {
                  case 'rename':
                    onRename(folder);
                    break;
                  case 'delete':
                    onDelete(folder);
                    break;
                }
              },
              itemBuilder: (context) => const [
                PopupMenuItem(
                  value: 'rename',
                  child: Row(
                    children: [
                      Icon(Icons.edit_outlined),
                      SizedBox(width: 12),
                      Text('Rename'),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: 'delete',
                  child: Row(
                    children: [
                      Icon(Icons.delete_outline),
                      SizedBox(width: 12),
                      Text('Delete'),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        if (folders.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: AppSpacing.sm),
            child: Text(
              'No folders yet.',
              style: TextStyle(fontSize: 12),
            ),
          ),
      ],
    );
  }
}