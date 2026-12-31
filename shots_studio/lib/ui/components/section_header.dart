import 'package:flutter/material.dart';
import 'package:shots_studio/ui/components/tonal_badge.dart';
import 'package:shots_studio/ui/design_tokens.dart';

/// Presentation-only editorial section header with optional count/status badge
/// and trailing action widget.
class SectionHeader extends StatelessWidget {
  final String title;
  final String? badgeText;
  final Widget? trailing;
  final EdgeInsetsGeometry padding;

  const SectionHeader({
    super.key,
    required this.title,
    this.badgeText,
    this.trailing,
    this.padding = const EdgeInsets.symmetric(
      horizontal: AppSpacing.md,
      vertical: AppSpacing.xs,
    ),
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: padding,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Flexible(
            child: Text(
              title,
              style: AppTextStyles.sectionTitle(colorScheme),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (badgeText != null) ...[
            const SizedBox(width: AppSpacing.xs),
            TonalBadge(label: badgeText!),
          ],
          const Spacer(),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}
