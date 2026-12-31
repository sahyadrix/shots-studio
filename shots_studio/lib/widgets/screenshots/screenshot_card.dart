import 'package:flutter/material.dart';
import 'dart:io';
import 'package:shots_studio/models/screenshot_model.dart';
import 'package:shots_studio/ui/design_tokens.dart';
import 'package:shots_studio/ui/theme/modern_theme_extensions.dart';
import 'package:animations/animations.dart';

class ScreenshotCard extends StatelessWidget {
  final Screenshot screenshot;
  final VoidCallback? onTap;
  final Widget Function(BuildContext)? destinationBuilder;
  final bool isSelectionMode;
  final bool isSelected;
  final VoidCallback? onLongPress;
  final VoidCallback? onSelectionToggle;
  final VoidCallback? onCorruptionDetected;

  const ScreenshotCard({
    super.key,
    required this.screenshot,
    this.onTap,
    this.destinationBuilder,
    this.isSelectionMode = false,
    this.isSelected = false,
    this.onLongPress,
    this.onSelectionToggle,
    this.onCorruptionDetected,
  });

  void _handleCorruption() {
    // Mark as AI processed if not already and notify parent
    if (!screenshot.aiProcessed) {
      screenshot.aiProcessed = true;
      // Defer the callback to avoid calling setState during build
      WidgetsBinding.instance.addPostFrameCallback((_) {
        onCorruptionDetected?.call();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final tokens = ModernThemeTokens.of(context);
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    const double borderRadius = AppRadii.tile;
    final double innerRadius = isSelected ? borderRadius - 3.0 : borderRadius;

    Widget imageWidget;
    if (screenshot.path != null) {
      final file = File(screenshot.path!);
      if (file.existsSync()) {
        imageWidget = Image.file(
          file,
          key: ValueKey('card_${screenshot.id}'),
          fit: BoxFit.cover,
          cacheWidth: 300,
          filterQuality: FilterQuality.medium,
          gaplessPlayback: true,
          frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
            if (wasSynchronouslyLoaded || disableAnimations) return child;
            return AnimatedOpacity(
              opacity: frame == null ? 0 : 1,
              duration: AppMotion.fast,
              child: child,
            );
          },
          errorBuilder: (context, error, stackTrace) {
            _handleCorruption();
            return _buildFallbackTile(colorScheme, Icons.broken_image_outlined);
          },
        );
      } else {
        _handleCorruption();
        imageWidget = _buildFallbackTile(
          colorScheme,
          Icons.image_not_supported_outlined,
          label: 'File not found',
        );
      }
    } else if (screenshot.bytes != null) {
      imageWidget = Image.memory(
        screenshot.bytes!,
        key: ValueKey('card_memory_${screenshot.id}'),
        fit: BoxFit.cover,
        cacheWidth: 300,
        filterQuality: FilterQuality.medium,
        gaplessPlayback: true,
        frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
          if (wasSynchronouslyLoaded || disableAnimations) return child;
          return AnimatedOpacity(
            opacity: frame == null ? 0 : 1,
            duration: AppMotion.fast,
            child: child,
          );
        },
        errorBuilder: (context, error, stackTrace) {
          _handleCorruption();
          return _buildFallbackTile(colorScheme, Icons.broken_image_outlined);
        },
      );
    } else {
      _handleCorruption();
      imageWidget = _buildFallbackTile(
        colorScheme,
        Icons.broken_image_outlined,
      );
    }

    Widget cardContent = RepaintBoundary(
      child: AnimatedContainer(
        duration: disableAnimations ? Duration.zero : AppMotion.fast,
        curve: AppMotion.standardCurve,
        decoration: BoxDecoration(
          border: Border.all(
            color: isSelected ? colorScheme.primary : tokens.hairlineOutline,
            width: isSelected ? 3.0 : tokens.hairlineWidth,
          ),
          borderRadius: BorderRadius.circular(borderRadius),
          color: tokens.cardSurface,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(innerRadius),
          child: Stack(
            fit: StackFit.expand,
            children: [
              imageWidget,

              if (isSelectionMode)
                ColoredBox(
                  color:
                      isSelected
                          ? colorScheme.primary.withValues(alpha: 0.24)
                          : Colors.black.withValues(alpha: 0.08),
                ),

              if (isSelectionMode)
                Positioned(
                  top: AppSpacing.xs,
                  right: AppSpacing.xs,
                  child: Semantics(
                    checked: isSelected,
                    label: isSelected ? 'Selected' : 'Not selected',
                    child: AnimatedContainer(
                      duration:
                          disableAnimations ? Duration.zero : AppMotion.fast,
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color:
                            isSelected
                                ? colorScheme.primary
                                : colorScheme.surface.withValues(alpha: 0.88),
                        border: Border.all(
                          color:
                              isSelected
                                  ? colorScheme.primary
                                  : colorScheme.outline,
                          width: 1.8,
                        ),
                      ),
                      child:
                          isSelected
                              ? Icon(
                                Icons.check_rounded,
                                size: 15,
                                color: colorScheme.onPrimary,
                              )
                              : null,
                    ),
                  ),
                ),

              if (screenshot.aiProcessed && !isSelectionMode)
                Positioned(
                  bottom: 6,
                  right: 6,
                  child: Container(
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      color: colorScheme.surface.withValues(alpha: 0.86),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.check_circle_rounded,
                      color: colorScheme.primary,
                      size: 16,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );

    return RepaintBoundary(
      child:
          destinationBuilder != null && !isSelectionMode
              ? OpenContainer(
                transitionType: ContainerTransitionType.fade,
                transitionDuration: AppMotion.emphasized,
                closedElevation: 0,
                openElevation: 0,
                closedShape: const RoundedRectangleBorder(
                  borderRadius: AppRadii.tileBorder,
                ),
                closedColor: Colors.transparent,
                openColor: colorScheme.surface,
                useRootNavigator: false,
                clipBehavior: Clip.antiAlias,
                closedBuilder:
                    (context, action) => RepaintBoundary(
                      child: _buildGestureDetector(cardContent),
                    ),
                openBuilder: (context, action) => destinationBuilder!(context),
              )
              : _buildGestureDetector(cardContent),
    );
  }

  Widget _buildFallbackTile(
    ColorScheme colorScheme,
    IconData icon, {
    String? label,
  }) {
    return ColoredBox(
      color: colorScheme.surfaceContainerHighest,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 24, color: colorScheme.onSurfaceVariant),
            if (label != null) ...[
              const SizedBox(height: AppSpacing.xxs),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxs),
                child: Text(
                  label,
                  style: AppTextStyles.badge(colorScheme).copyWith(fontSize: 9),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildGestureDetector(Widget child) {
    return GestureDetector(
      onTap: onTap,
      onLongPress: isSelectionMode ? null : onLongPress,
      child: child,
    );
  }
}
