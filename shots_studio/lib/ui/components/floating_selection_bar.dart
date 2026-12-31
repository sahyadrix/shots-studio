import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:shots_studio/ui/design_tokens.dart';
import 'package:shots_studio/ui/theme/modern_theme_extensions.dart';

/// Material 3 floating pill toolbar for screenshot multi-selection actions.
///
/// Presentation-only: delegates every action to callbacks provided by the host.
class FloatingSelectionBar extends StatelessWidget {
  static const double barHeight = 56.0;

  final int selectedCount;
  final bool allSelected;
  final VoidCallback onClearSelection;
  final VoidCallback? onToggleSelectAll;
  final VoidCallback? onShare;
  final VoidCallback? onAddToCollection;
  final VoidCallback? onDelete;
  final String clearTooltip;
  final String selectAllLabel;
  final String deselectAllLabel;
  final String shareTooltip;
  final String addToCollectionTooltip;
  final String deleteTooltip;

  const FloatingSelectionBar({
    super.key,
    required this.selectedCount,
    this.allSelected = false,
    required this.onClearSelection,
    this.onToggleSelectAll,
    this.onShare,
    this.onAddToCollection,
    this.onDelete,
    this.clearTooltip = 'Cancel selection',
    this.selectAllLabel = 'Select All',
    this.deselectAllLabel = 'Deselect All',
    this.shareTooltip = 'Share',
    this.addToCollectionTooltip = 'Add to collection',
    this.deleteTooltip = 'Delete selected',
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final tokens = ModernThemeTokens.of(context);
    final hasSelection = selectedCount > 0;

    final content = Container(
      constraints: const BoxConstraints(minHeight: barHeight, maxWidth: 420),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xs,
        vertical: AppSpacing.xxs,
      ),
      decoration: BoxDecoration(
        color: tokens.dockSurface,
        borderRadius: AppRadii.pillBorder,
        border: Border.all(
          color: tokens.hairlineOutline,
          width: tokens.hairlineWidth,
        ),
        boxShadow:
            tokens.isAmoled
                ? null
                : [
                  BoxShadow(
                    color: colorScheme.shadow.withValues(alpha: 0.16),
                    blurRadius: 18,
                    offset: const Offset(0, 6),
                  ),
                ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: const Icon(Icons.close_rounded),
            tooltip: clearTooltip,
            onPressed: onClearSelection,
          ),
          Flexible(
            child: Padding(
              padding: const EdgeInsets.only(right: AppSpacing.xs),
              child: Text(
                '$selectedCount',
                style: AppTextStyles.cardTitle(
                  colorScheme,
                ).copyWith(color: colorScheme.onSurface),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
          if (onToggleSelectAll != null)
            TextButton(
              onPressed: onToggleSelectAll,
              style: TextButton.styleFrom(
                minimumSize: const Size(48, 40),
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                shape: const RoundedRectangleBorder(
                  borderRadius: AppRadii.pillBorder,
                ),
              ),
              child: Text(
                allSelected ? deselectAllLabel : selectAllLabel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          if (onShare != null)
            IconButton(
              icon: const Icon(Icons.share_outlined),
              tooltip: shareTooltip,
              onPressed: hasSelection ? onShare : null,
            ),
          if (onAddToCollection != null)
            IconButton(
              icon: const Icon(Icons.create_new_folder_outlined),
              tooltip: addToCollectionTooltip,
              onPressed: hasSelection ? onAddToCollection : null,
            ),
          if (onDelete != null)
            IconButton(
              icon: Icon(
                Icons.delete_outline_rounded,
                color: hasSelection ? colorScheme.error : null,
              ),
              tooltip: deleteTooltip,
              onPressed: hasSelection ? onDelete : null,
            ),
        ],
      ),
    );

    if (tokens.isAmoled) {
      return content;
    }

    return ClipRRect(
      borderRadius: AppRadii.pillBorder,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: content,
      ),
    );
  }
}
