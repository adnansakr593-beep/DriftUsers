import 'dart:ui';
import 'package:flutter/material.dart';

class GlassContainer extends StatelessWidget {
  final Widget? child;
  final double? height;
  final double? width;
  final EdgeInsetsGeometry? padding;
  final BorderSide? left;
  final BorderSide? right;
  final BorderSide? top;
  final BorderSide? bottom;
  final BoxBorder? border;
  final Color? backgroundColor;
  final BorderRadius? borderRadius;

  const GlassContainer({
    super.key,
    this.child,
    this.height,
    this.width,
    this.padding,
    this.top,
    this.bottom,
    this.right,
    this.left,
    this.border,
    this.backgroundColor,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final radius = borderRadius ?? BorderRadius.circular(18);

    return ClipRRect(
      borderRadius: radius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
        child: Container(
          width: width,
          height: height,
          padding: padding ?? const EdgeInsets.all(20),
          decoration: BoxDecoration(
            boxShadow: [
              BoxShadow(
                color: backgroundColor ??
                    colors.background.withOpacity(0.5),
                blurRadius: 40,
                spreadRadius: 5,
              ),
            ],
            borderRadius: radius,
            color: Colors.white.withOpacity(0.05),
            border: border ??
                Border(
                  top: top ?? BorderSide.none,
                  left: left ?? BorderSide.none,
                  bottom: bottom ?? BorderSide.none,
                  right: right ?? BorderSide.none,
                ),
          ),
          child: child,
        ),
      ),
    );
  }
}