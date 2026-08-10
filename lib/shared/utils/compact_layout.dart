import 'package:flutter/widgets.dart';

import '../../core/theme/design_tokens/app_spacing.dart';

/// Compact Mode (Settings > Accessibility) reduces outer page padding
/// throughout Aureus. Deliberately a small, consistent effect rather
/// than compressing every card/list-item individually -- a full
/// density audit remains future work (see Master Plan).
EdgeInsets pagePadding({required bool compact}) {
  return EdgeInsets.all(compact ? AppSpacing.sm : AppSpacing.lg);
}