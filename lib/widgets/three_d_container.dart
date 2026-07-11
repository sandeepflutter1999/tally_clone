import 'dart:ui';
import 'package:flutter/material.dart';

class ThreeDContainer extends StatefulWidget {
  final Widget child;
  final bool isRetro;
  final bool isClickable;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry margin;
  final double? width;
  final double? height;
  final double borderRadius;
  final Color? surfaceColor;
  final Color? borderLight;
  final Color? borderDark;
  final List<Color>? gradientColors;

  const ThreeDContainer({
    super.key,
    required this.child,
    required this.isRetro,
    this.isClickable = false,
    this.onTap,
    this.padding = EdgeInsets.zero,
    this.margin = EdgeInsets.zero,
    this.width,
    this.height,
    this.borderRadius = 10.0,
    this.surfaceColor,
    this.borderLight,
    this.borderDark,
    this.gradientColors,
  });

  @override
  State<ThreeDContainer> createState() => _ThreeDContainerState();
}

class _ThreeDContainerState extends State<ThreeDContainer> {
  bool _isPressed = false;
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    
    // Retro Theme Colors
    final retroBg = widget.surfaceColor ?? const Color(0xFF04140E);
    final retroBorderL = widget.borderLight ?? const Color(0xFF33FF33);
    final retroBorderD = widget.borderDark ?? const Color(0xFF003311);

    // Modern Theme Colors (Glassmorphic)
    final glassBg = widget.surfaceColor ?? const Color(0xFF0F1123).withOpacity(0.5);
    final neonBorder = Colors.white.withOpacity(0.08);

    final actualBorderRadius = widget.isRetro ? BorderRadius.zero : BorderRadius.circular(widget.borderRadius);

    Widget innerContent = Padding(
      padding: widget.padding,
      child: widget.child,
    );

    Widget containerWidget;

    if (widget.isRetro) {
      // --- CRT RETRO DOUBLE BEVEL ---
      final isOutset = !_isPressed;
      final topColor = isOutset ? retroBorderL : retroBorderD;
      final bottomColor = isOutset ? retroBorderD : retroBorderL;

      containerWidget = AnimatedContainer(
        duration: const Duration(milliseconds: 60),
        width: widget.width,
        height: widget.height,
        margin: widget.margin,
        decoration: BoxDecoration(
          color: retroBg,
          border: Border(
            top: BorderSide(color: topColor, width: 2.5),
            left: BorderSide(color: topColor, width: 2.5),
            bottom: BorderSide(color: bottomColor, width: 2.5),
            right: BorderSide(color: bottomColor, width: 2.5),
          ),
        ),
        child: Transform.translate(
          offset: _isPressed ? const Offset(1, 1) : Offset.zero,
          child: innerContent,
        ),
      );
    } else {
      // --- MODERN PREMIUM GLASSMORPHIC & NEON GLOW ---
      final double offsetVal = _isPressed ? 1.0 : (_isHovered ? 5.0 : 3.0);
      final double blurVal = _isPressed ? 2.0 : (_isHovered ? 12.0 : 8.0);
      
      final shadowTopLeft = _isPressed
          ? Colors.black.withOpacity(0.2)
          : Colors.white.withOpacity(_isHovered ? 0.05 : 0.03);

      final shadowBottomRight = _isPressed
          ? Colors.white.withOpacity(0.02)
          : Colors.black.withOpacity(_isHovered ? 0.6 : 0.45);

      final isGradient = widget.gradientColors != null;

      containerWidget = AnimatedContainer(
        duration: const Duration(milliseconds: 100),
        width: widget.width,
        height: widget.height,
        margin: widget.margin,
        decoration: BoxDecoration(
          color: isGradient ? null : glassBg,
          gradient: isGradient 
              ? LinearGradient(
                  colors: widget.gradientColors!,
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                )
              : null,
          borderRadius: actualBorderRadius,
          border: Border.all(
            color: _isHovered 
                ? const Color(0xFF00F2FE).withOpacity(0.25)
                : neonBorder,
            width: 0.9,
          ),
          boxShadow: [
            // Soft background depth shadow
            BoxShadow(
              color: shadowBottomRight,
              offset: Offset(offsetVal, offsetVal),
              blurRadius: blurVal,
            ),
            // Glowing border shadow
            BoxShadow(
              color: shadowTopLeft,
              offset: Offset(-offsetVal, -offsetVal),
              blurRadius: blurVal,
            ),
            if (_isHovered && !isGradient)
              BoxShadow(
                color: const Color(0xFF00F2FE).withOpacity(0.08),
                offset: Offset.zero,
                blurRadius: 15,
                spreadRadius: 1,
              ),
          ],
        ),
        child: ClipRRect(
          borderRadius: actualBorderRadius,
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
            child: Transform.translate(
              offset: _isPressed ? const Offset(0.5, 0.5) : Offset.zero,
              child: innerContent,
            ),
          ),
        ),
      );
    }

    if (widget.isClickable) {
      return MouseRegion(
        onEnter: (_) => setState(() => _isHovered = true),
        onExit: (_) => setState(() {
          _isHovered = false;
          _isPressed = false;
        }),
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          onTapDown: (_) => setState(() => _isPressed = true),
          onTapUp: (_) {
            setState(() => _isPressed = false);
            if (widget.onTap != null) widget.onTap!();
          },
          onTapCancel: () => setState(() => _isPressed = false),
          child: containerWidget,
        ),
      );
    }

    return containerWidget;
  }
}
