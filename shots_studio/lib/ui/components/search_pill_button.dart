import 'package:flutter/material.dart';
import 'package:shots_studio/ui/design_tokens.dart';
import 'package:shots_studio/ui/theme/modern_theme_extensions.dart';

/// Prominent `52dp` Material 3 pill search trigger for the modern home screen.
///
/// Presentation-only: delegates search navigation entirely to [onTap].
class SearchPillButton extends StatelessWidget {
  final String hintText;
  final VoidCallback? onTap;
  final Widget? trailing;
  final EdgeInsetsGeometry margin;

  const SearchPillButton({
    super.key,
    required this.hintText,
    this.onTap,
    this.trailing,
    this.margin = const EdgeInsets.symmetric(horizontal: AppSpacing.md),
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final tokens = ModernThemeTokens.of(context);

    return Padding(
      padding: margin,
      child: Semantics(
        button: true,
        label: hintText,
        child: Material(
          color: tokens.pillSurface,
          shape: RoundedRectangleBorder(
            borderRadius: AppRadii.pillBorder,
            side: BorderSide(
              color: tokens.hairlineOutline,
              width: tokens.hairlineWidth,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            borderRadius: AppRadii.pillBorder,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 52),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.xs,
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.search_rounded,
                      size: 22,
                      color: colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        hintText,
                        style: AppTextStyles.body(colorScheme).copyWith(
                          fontSize: 15,
                          color: colorScheme.onSurfaceVariant,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (trailing != null) ...[
                      const SizedBox(width: AppSpacing.xs),
                      trailing!,
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
