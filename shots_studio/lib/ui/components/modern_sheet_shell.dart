import 'package:flutter/material.dart';
import 'package:shots_studio/ui/design_tokens.dart';
import 'package:shots_studio/ui/theme/modern_theme_extensions.dart';

/// Presentation-only Material 3 modal bottom sheet wrapper (`28dp` top radius)
/// with an optional drag handle and editorial title header.
class ModernSheetShell extends StatelessWidget {
  final Widget child;
  final Widget? title;
  final Widget? trailing;
  final bool showDragHandle;
  final EdgeInsetsGeometry padding;
  final bool useSafeArea;

  const ModernSheetShell({
    super.key,
    required this.child,
    this.title,
    this.trailing,
    this.showDragHandle = true,
    this.padding = const EdgeInsets.fromLTRB(
      AppSpacing.lg,
      AppSpacing.xs,
      AppSpacing.lg,
      AppSpacing.lg,
    ),
    this.useSafeArea = true,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = ModernThemeTokens.of(context);

    Widget content = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (showDragHandle)
          Padding(
            padding: const EdgeInsets.only(
              top: AppSpacing.sm,
              bottom: AppSpacing.xs,
            ),
            child: Center(
              child: Semantics(
                label: 'Drag handle',
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.onSurfaceVariant.withValues(
                      alpha: 0.36,
                    ),
                    borderRadius: AppRadii.pillBorder,
                  ),
                ),
              ),
            ),
          ),
        if (title != null || trailing != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.xs,
              AppSpacing.md,
              AppSpacing.xs,
            ),
            child: Row(
              children: [
                if (title != null)
                  Expanded(
                    child: DefaultTextStyle(
                      style: AppTextStyles.sectionTitle(theme.colorScheme),
                      child: title!,
                    ),
                  )
                else
                  const Spacer(),
                if (trailing != null) trailing!,
              ],
            ),
          ),
        Padding(padding: padding, child: child),
      ],
    );

    if (useSafeArea) {
      content = SafeArea(top: false, child: content);
    }

    return Material(
      color: tokens.elevatedSurface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadii.sheetTopBorder,
        side: BorderSide(
          color: tokens.hairlineOutline,
          width: tokens.hairlineWidth,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: content,
    );
  }
}
