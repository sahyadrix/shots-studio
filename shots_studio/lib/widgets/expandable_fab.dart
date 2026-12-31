import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'package:shots_studio/ui/design_tokens.dart';
import 'package:shots_studio/ui/theme/modern_theme_extensions.dart';
import '../services/analytics/analytics_service.dart';
import '../services/haptic_service.dart';

class ExpandableFab extends StatefulWidget {
  final List<ExpandableFabAction> actions;
  final Widget? child;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final double distance;
  final Duration animationDuration;

  const ExpandableFab({
    super.key,
    required this.actions,
    this.child,
    this.backgroundColor,
    this.foregroundColor,
    this.distance = 100.0,
    this.animationDuration = const Duration(milliseconds: 300),
  });

  @override
  State<ExpandableFab> createState() => _ExpandableFabState();
}

class _ExpandableFabState extends State<ExpandableFab>
    with TickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _expandAnimation;
  late Animation<double> _rotateAnimation;
  late Animation<double> _fadeAnimation;
  bool _isExpanded = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: widget.animationDuration,
      vsync: this,
    );

    _expandAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    );

    _rotateAnimation = Tween<double>(
      begin: 0.0,
      end: 0.125, // 45 degrees (1/8 turn)
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.6, curve: Curves.easeOut),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _toggle() {
    setState(() {
      _isExpanded = !_isExpanded;
      if (_isExpanded) {
        _controller.forward();
        AnalyticsService().logFeatureUsed('fab_expanded');
        HapticService.fabExpand();
      } else {
        _controller.reverse();
        HapticService.lightImpact();
      }
    });
  }

  void _closeAndExecute(VoidCallback action) {
    HapticService.fabActionSelected();

    if (_isExpanded) {
      setState(() {
        _isExpanded = false;
      });
      _controller.reverse().then((_) => action());
    } else {
      action();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = ModernThemeTokens.of(context);
    final disableAnimations = MediaQuery.disableAnimationsOf(context);

    return SizedBox(
      width: 200,
      height: widget.actions.length * 52.0 + 90,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return Stack(
            alignment: Alignment.bottomRight,
            children: [
              if (_isExpanded)
                Positioned.fill(
                  child: GestureDetector(
                    onTap: _toggle,
                    child: Container(color: Colors.transparent),
                  ),
                ),

              ...widget.actions.asMap().entries.map((entry) {
                final index = entry.key;
                final action = entry.value;
                final double spacing = 52.0;
                final double yOffset = -spacing * (index + 1) - 18;
                final double xOffset = -4.0;

                return AnimatedBuilder(
                  animation: _expandAnimation,
                  builder: (context, child) {
                    final progress = _expandAnimation.value;
                    return Transform.translate(
                      offset: Offset(xOffset * progress, yOffset * progress),
                      child: Transform.scale(
                        scale: progress,
                        child: Opacity(
                          opacity: _fadeAnimation.value,
                          child: Material(
                            elevation: tokens.isAmoled ? 0 : 3,
                            color:
                                action.backgroundColor ??
                                tokens.elevatedSurface,
                            shape: RoundedRectangleBorder(
                              borderRadius: AppRadii.pillBorder,
                              side: BorderSide(
                                color: tokens.hairlineOutline,
                                width: tokens.hairlineWidth,
                              ),
                            ),
                            shadowColor: theme.colorScheme.shadow.withValues(
                              alpha: 0.2,
                            ),
                            child: InkWell(
                              borderRadius: AppRadii.pillBorder,
                              onTap: () => _closeAndExecute(action.onPressed),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.md,
                                  vertical: 10,
                                ),
                                constraints: const BoxConstraints(
                                  maxWidth: 192,
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Flexible(
                                      child: Text(
                                        action.label,
                                        style: AppTextStyles.cardTitle(
                                          theme.colorScheme,
                                        ).copyWith(
                                          fontSize: 13,
                                          color:
                                              action.foregroundColor ??
                                              theme.colorScheme.onSurface,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                        maxLines: 1,
                                      ),
                                    ),
                                    const SizedBox(width: AppSpacing.xs),
                                    Icon(
                                      action.icon,
                                      size: 18,
                                      color:
                                          action.foregroundColor ??
                                          theme.colorScheme.primary,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                );
              }),

              Transform.rotate(
                angle: _rotateAnimation.value * 2 * math.pi,
                child: FloatingActionButton(
                  heroTag: 'main_fab',
                  backgroundColor:
                      widget.backgroundColor ??
                      theme.colorScheme.primaryContainer,
                  foregroundColor:
                      widget.foregroundColor ??
                      theme.colorScheme.onPrimaryContainer,
                  shape: const RoundedRectangleBorder(
                    borderRadius: AppRadii.fabBorder,
                  ),
                  onPressed: _toggle,
                  elevation: tokens.isAmoled ? 0 : (_isExpanded ? 4 : 2),
                  child: AnimatedSwitcher(
                    duration:
                        disableAnimations ? Duration.zero : AppMotion.fast,
                    child:
                        _isExpanded
                            ? const Icon(
                              Icons.close_rounded,
                              key: ValueKey('close'),
                            )
                            : (widget.child ??
                                const Icon(
                                  Icons.add_a_photo_outlined,
                                  key: ValueKey('add'),
                                )),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class ExpandableFabAction {
  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  final String? tooltip;
  final Color? backgroundColor;
  final Color? foregroundColor;

  const ExpandableFabAction({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.tooltip,
    this.backgroundColor,
    this.foregroundColor,
  });
}
