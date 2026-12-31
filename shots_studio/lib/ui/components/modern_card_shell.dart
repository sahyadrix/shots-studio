import 'package:flutter/material.dart';
import 'package:shots_studio/ui/design_tokens.dart';
import 'package:shots_studio/ui/theme/modern_theme_extensions.dart';

/// Presentation-only Material 3 tonal card shell with hairline border and
/// optional subtle press-scale feedback.
class ModernCardShell extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final Color? color;
  final BorderRadius borderRadius;
  final BorderSide? borderSide;
  final bool showBorder;
  final Clip clipBehavior;

  const ModernCardShell({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.padding,
    this.margin,
    this.color,
    this.borderRadius = AppRadii.cardBorder,
    this.borderSide,
    this.showBorder = true,
    this.clipBehavior = Clip.antiAlias,
  });

  @override
  State<ModernCardShell> createState() => _ModernCardShellState();
}

class _ModernCardShellState extends State<ModernCardShell> {
  bool _isPressed = false;

  void _setPressed(bool pressed) {
    if (_isPressed != pressed && mounted) {
      setState(() => _isPressed = pressed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = ModernThemeTokens.of(context);
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final isInteractive = widget.onTap != null || widget.onLongPress != null;

    final resolvedSide =
        widget.borderSide ??
        (widget.showBorder
            ? BorderSide(
              color: tokens.hairlineOutline,
              width: tokens.hairlineWidth,
            )
            : BorderSide.none);

    final content =
        widget.padding != null
            ? Padding(padding: widget.padding!, child: widget.child)
            : widget.child;

    final card = Material(
      color: widget.color ?? tokens.cardSurface,
      shape: RoundedRectangleBorder(
        borderRadius: widget.borderRadius,
        side: resolvedSide,
      ),
      clipBehavior: widget.clipBehavior,
      child:
          isInteractive
              ? InkWell(
                onTap: widget.onTap,
                onLongPress: widget.onLongPress,
                onHighlightChanged: _setPressed,
                borderRadius: widget.borderRadius,
                child: content,
              )
              : content,
    );

    final scaled =
        isInteractive && !disableAnimations
            ? AnimatedScale(
              scale: _isPressed ? AppMotion.pressedScale : 1.0,
              duration: AppMotion.fast,
              curve: AppMotion.standardCurve,
              child: card,
            )
            : card;

    if (widget.margin != null) {
      return Padding(padding: widget.margin!, child: scaled);
    }
    return scaled;
  }
}
