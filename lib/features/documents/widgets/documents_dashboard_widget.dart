import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/design_tokens/app_spacing.dart';
import '../../../shared/providers/shared_infra_provider.dart';

/// Dashboard OS never owns document data (One Source of Truth) â€” this
/// widget only reads the same standaloneDocumentsProvider the Documents
/// page uses and renders a summary.
class DocumentsDashboardWidget extends ConsumerWidget {
  const DocumentsDashboardWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final documentsAsync = ref.watch(standaloneDocumentsProvider);

    return documentsAsync.when(
      data: (documents) {
        final recent = documents.take(3).toList();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${documents.length}',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: AppSpacing.xxs),
            const Text('Documents stored'),
            const SizedBox(height: AppSpacing.md),
            if (recent.isEmpty)
              const Text('No documents yet.')
            else
              ...recent.map(
                (doc) => Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.xxs),
                  child: Text(
                    doc.fileName,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ),
            const Spacer(),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: () => context.go('/documents'),
                child: const Text('Open Documents'),
              ),
            ),
          ],
        );
      },
      loading: () => const Center(
        child: SizedBox(
          height: 24,
          width: 24,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      ),
      error: (error, _) => const Text('Unable to load documents.'),
    );
  }
}