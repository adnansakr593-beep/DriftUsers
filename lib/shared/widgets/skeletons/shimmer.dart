// lib/shared/widgets/skeletons/shimmer.dart

import 'package:flutter/material.dart';
import '../../../core/design/tokens/app_colors.dart';

class DriftShimmer extends StatefulWidget {
  final Widget child;
  final bool enabled;

  const DriftShimmer({
    super.key,
    required this.child,
    this.enabled = true,
  });

  @override
  State<DriftShimmer> createState() => _DriftShimmerState();
}

class _DriftShimmerState extends State<DriftShimmer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat();
    _anim = Tween<double>(begin: -1.0, end: 2.0).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled) return widget.child;

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final base = isDark
        ? AppColors.darkSurface.withOpacity(0.8)
        : AppColors.lightSurface2.withOpacity(0.8);
    final highlight = isDark
        ? AppColors.darkBorder.withOpacity(0.6)
        : AppColors.lightBorder.withOpacity(0.5);

    return AnimatedBuilder(
      animation: _anim,
      builder: (context, _) {
        return ShaderMask(
          blendMode: BlendMode.srcATop,
          shaderCallback: (bounds) {
            return LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [base, highlight, base],
              stops: const [0.0, 0.5, 1.0],
              transform: _SlideTransform(_anim.value),
            ).createShader(bounds);
          },
          child: widget.child,
        );
      },
    );
  }
}

class _SlideTransform extends GradientTransform {
  final double slide;
  const _SlideTransform(this.slide);

  @override
  Matrix4? transform(Rect bounds, {TextDirection? textDirection}) {
    return Matrix4.translationValues(bounds.width * slide, 0, 0);
  }
}

// ─── Bone widget (shimmer placeholder shape) ─────────────────────────────────
class ShimmerBone extends StatelessWidget {
  final double? width;
  final double height;
  final double borderRadius;

  const ShimmerBone({
    super.key,
    this.width,
    this.height = 16,
    this.borderRadius = 8,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: isDark
            ? AppColors.darkSurface.withOpacity(0.8)
            : AppColors.lightSurface2,
        borderRadius: BorderRadius.circular(borderRadius),
      ),
    );
  }
}
