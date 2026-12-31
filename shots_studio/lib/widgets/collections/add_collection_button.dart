import 'package:flutter/material.dart';
import 'package:shots_studio/services/haptic_service.dart';
import 'package:shots_studio/ui/design_tokens.dart';
import 'package:shots_studio/ui/theme/modern_theme_extensions.dart';

class AddCollectionButton extends StatefulWidget {
  final VoidCallback onTap;

  const AddCollectionButton({super.key, required this.onTap});

  @override
  State<AddCollectionButton> createState() => _AddCollectionButtonState();
}

class _AddCollectionButtonState extends State<AddCollectionButton> {
  bool isHovered = false;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final tokens = ModernThemeTokens.of(context);
    final disableAnimations = MediaQuery.disableAnimationsOf(context);

    return MouseRegion(
      onEnter: (_) => setState(() => isHovered = true),
      onExit: (_) => setState(() => isHovered = false),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Semantics(
          button: true,
          label: 'Create collection',
          child: Material(
            color:
                isHovered ? colorScheme.primaryContainer : tokens.cardSurface,
            shape: RoundedRectangleBorder(
              borderRadius: AppRadii.cardBorder,
              side: BorderSide(
                color: isHovered ? colorScheme.primary : tokens.hairlineOutline,
                width: tokens.hairlineWidth,
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () {
                HapticService.mediumImpact();
                widget.onTap();
              },
              borderRadius: AppRadii.cardBorder,
              child: AnimatedContainer(
                duration: disableAnimations ? Duration.zero : AppMotion.fast,
                curve: AppMotion.standardCurve,
                width: 72,
                height: 152,
                alignment: Alignment.center,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color:
                            isHovered
                                ? colorScheme.primary
                                : colorScheme.secondaryContainer,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.add_rounded,
                        size: 24,
                        color:
                            isHovered
                                ? colorScheme.onPrimary
                                : colorScheme.onSecondaryContainer,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'New',
                      style: AppTextStyles.badge(colorScheme).copyWith(
                        fontWeight: FontWeight.w600,
                        color: colorScheme.onSurfaceVariant,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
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
}
