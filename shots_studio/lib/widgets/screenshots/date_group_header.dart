import 'package:flutter/material.dart';
import 'package:shots_studio/ui/components/tonal_badge.dart';
import 'package:shots_studio/ui/design_tokens.dart';

/// Editorial header widget displayed above each date group in the grouped view.
class DateGroupHeader extends StatelessWidget {
  final String dateLabel;
  final int count;

  const DateGroupHeader({
    super.key,
    required this.dateLabel,
    required this.count,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.xs,
      ),
      child: Row(
        children: [
          Flexible(
            child: Text(
              dateLabel,
              style: AppTextStyles.cardTitle(
                colorScheme,
              ).copyWith(fontSize: 15, color: colorScheme.onSurface),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          TonalBadge(label: '$count'),
        ],
      ),
    );
  }
}
