import 'package:flutter/material.dart';
import 'package:shots_studio/ui/design_tokens.dart';
import 'package:shots_studio/ui/theme/modern_theme_extensions.dart';

/// Presentation-only standardized Material 3 dialog container (`28dp` radius)
/// with an optional tonal icon header and consistent spacing.
class ModernDialogShell extends StatelessWidget {
  final Widget? icon;
  final Widget? title;
  final Widget content;
  final List<Widget>? actions;
  final EdgeInsetsGeometry contentPadding;
  final bool scrollable;
  final BoxConstraints? constraints;

  const ModernDialogShell({
    super.key,
    this.icon,
    this.title,
    required this.content,
    this.actions,
    this.contentPadding = const EdgeInsets.fromLTRB(
      AppSpacing.xl,
      AppSpacing.md,
      AppSpacing.xl,
      AppSpacing.md,
    ),
    this.scrollable = false,
    this.constraints,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = ModernThemeTokens.of(context);

    Widget body = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (icon != null) ...[
          Padding(
            padding: const EdgeInsets.only(
              top: AppSpacing.xl,
              left: AppSpacing.xl,
              right: AppSpacing.xl,
            ),
            child: Center(
              child: Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: tokens.subtleBadgeSurface,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: IconTheme(
                  data: IconThemeData(
                    color: theme.colorScheme.onSecondaryContainer,
                    size: 24,
                  ),
                  child: icon!,
                ),
              ),
            ),
          ),
        ],
        if (title != null)
          Padding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.xl,
              icon != null ? AppSpacing.md : AppSpacing.xl,
              AppSpacing.xl,
              0,
            ),
            child: DefaultTextStyle(
              style: AppTextStyles.sectionTitle(theme.colorScheme),
              textAlign: icon != null ? TextAlign.center : TextAlign.start,
              child: title!,
            ),
          ),
        Padding(padding: contentPadding, child: content),
        if (actions != null && actions!.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.xl,
              AppSpacing.xs,
              AppSpacing.xl,
              AppSpacing.lg,
            ),
            child: Wrap(
              alignment: WrapAlignment.end,
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: actions!,
            ),
          ),
      ],
    );

    if (scrollable) {
      body = SingleChildScrollView(child: body);
    }

    return Dialog(
      backgroundColor: tokens.elevatedSurface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadii.dialogBorder,
        side: BorderSide(
          color: tokens.hairlineOutline,
          width: tokens.hairlineWidth,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child:
          constraints != null
              ? ConstrainedBox(constraints: constraints!, child: body)
              : body,
    );
  }
}
