import 'package:flutter/material.dart';
import 'package:shots_studio/ui/design_tokens.dart';
import 'package:shots_studio/ui/theme/modern_theme_extensions.dart';

/// Compact Material 3 pill indicator reflecting existing AI processing state.
///
/// Presentation-only: introduces no AI logic or state management.
class AIStatusPill extends StatelessWidget {
  final bool isProcessing;
  final int processedCount;
  final int totalCount;
  final bool autoProcessEnabled;
  final VoidCallback? onProcess;
  final VoidCallback? onStop;
  final String processLabel;
  final String stopLabel;
  final String autoLabel;

  const AIStatusPill({
    super.key,
    required this.isProcessing,
    this.processedCount = 0,
    this.totalCount = 0,
    this.autoProcessEnabled = true,
    this.onProcess,
    this.onStop,
    this.processLabel = 'Process AI',
    this.stopLabel = 'Stop',
    this.autoLabel = 'Auto AI',
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final tokens = ModernThemeTokens.of(context);

    if (isProcessing) {
      final countText =
          totalCount > 0 ? '$processedCount/$totalCount' : stopLabel;
      return Tooltip(
        message: stopLabel,
        child: Semantics(
          button: true,
          label: '$stopLabel ($countText)',
          child: Material(
            color: colorScheme.primaryContainer,
            shape: const RoundedRectangleBorder(
              borderRadius: AppRadii.pillBorder,
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onStop,
              borderRadius: AppRadii.pillBorder,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 36),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: AppSpacing.xxs,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: colorScheme.onPrimaryContainer,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Text(
                        countText,
                        style: AppTextStyles.badge(colorScheme).copyWith(
                          color: colorScheme.onPrimaryContainer,
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(width: AppSpacing.xxs),
                      Icon(
                        Icons.stop_circle_outlined,
                        size: 16,
                        color: colorScheme.onPrimaryContainer,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    final bool canManuallyProcess = !autoProcessEnabled && onProcess != null;
    if (canManuallyProcess) {
      return Tooltip(
        message: processLabel,
        child: Semantics(
          button: true,
          label: processLabel,
          child: Material(
            color: colorScheme.secondaryContainer,
            shape: RoundedRectangleBorder(
              borderRadius: AppRadii.pillBorder,
              side: BorderSide(
                color: tokens.hairlineOutline,
                width: tokens.hairlineWidth,
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onProcess,
              borderRadius: AppRadii.pillBorder,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 36),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: AppSpacing.xxs,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.auto_awesome_rounded,
                        size: 16,
                        color: colorScheme.onSecondaryContainer,
                      ),
                      const SizedBox(width: AppSpacing.xxs),
                      Text(
                        'AI',
                        style: AppTextStyles.badge(colorScheme).copyWith(
                          color: colorScheme.onSecondaryContainer,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Semantics(
      label: autoLabel,
      child: Container(
        constraints: const BoxConstraints(minHeight: 32),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xxs,
        ),
        decoration: BoxDecoration(
          color: tokens.subtleBadgeSurface,
          borderRadius: AppRadii.pillBorder,
          border: Border.all(
            color: tokens.hairlineOutline,
            width: tokens.hairlineWidth,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.auto_awesome_outlined,
              size: 14,
              color: colorScheme.onSecondaryContainer,
            ),
            const SizedBox(width: AppSpacing.xxs),
            Text(
              'Auto',
              style: AppTextStyles.badge(colorScheme).copyWith(
                color: colorScheme.onSecondaryContainer,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
