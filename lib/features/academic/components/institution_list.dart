import 'package:flutter/material.dart';

import '../../../core/database/app_database.dart';
import '../../../core/theme/design_tokens/app_colors.dart';
import '../../../core/theme/design_tokens/app_spacing.dart';

class InstitutionList extends StatelessWidget {
  const InstitutionList({
    super.key,
    required this.institutions,
    required this.selectedInstitutionId,
    required this.onSelect,
    required this.onRename,
    required this.onDelete,
    required this.onCreate,
  });

  final List<Institution> institutions;
  final String? selectedInstitutionId;
  final ValueChanged<String?> onSelect;
  final ValueChanged<Institution> onRename;
  final ValueChanged<Institution> onDelete;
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
                'Institutions',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            IconButton(
              onPressed: onCreate,
              icon: const Icon(Icons.add_business_outlined),
              tooltip: 'New institution',
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        ListTile(
          selected: selectedInstitutionId == null,
          selectedTileColor: AppColors.primary.withValues(alpha: 0.08),
          leading: const Icon(Icons.school_outlined),
          title: const Text('All Institutions'),
          onTap: () => onSelect(null),
        ),
        ...institutions.map(
          (institution) => ListTile(
            selected: selectedInstitutionId == institution.id,
            selectedTileColor: AppColors.primary.withValues(alpha: 0.08),
            leading: const Icon(Icons.account_balance_outlined),
            title: Text(institution.name, overflow: TextOverflow.ellipsis),
            onTap: () => onSelect(institution.id),
            trailing: PopupMenuButton<String>(
              onSelected: (value) {
                switch (value) {
                  case 'rename':
                    onRename(institution);
                    break;
                  case 'delete':
                    onDelete(institution);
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
        if (institutions.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: AppSpacing.sm),
            child: Text(
              'No institutions yet. Try "LUT University".',
              style: TextStyle(fontSize: 12),
            ),
          ),
      ],
    );
  }
}