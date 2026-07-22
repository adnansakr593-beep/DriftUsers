import 'package:flutter/material.dart';
import '../../core/config/app_config.dart';

class AppButton extends StatelessWidget {
  final String text;
  final Widget? icon;
  final VoidCallback? onTap;
  final bool isLoading;
  final Color? backgroundColor;
  final Color? textColor;
  final double? fontSize;

  const AppButton( {
    super.key,
    required this.text,
    this.icon,
    this.onTap,
    this.isLoading = false,
    this.backgroundColor,
    this.textColor,
    this.fontSize,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return GestureDetector(
      onTap: isLoading ? null : onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        height: 55,
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(26),
          color: Colors.white.withOpacity(0.05),
          border: Border.all(
            color: colors.onSurface.withOpacity(0.6),
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: colors.background.withOpacity(0.5),
              blurStyle: BlurStyle.inner,
            ),
          ],
        ),
        child: isLoading
            ? Center(
                child: SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: textColor ?? colors.onSurface,
                  ),
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    text,
                    style: TextStyle(
                      color: textColor ?? colors.onSurface,
                      fontSize: fontSize ?? 18,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1,
                      fontFamily: AppConfig.fontFamily,
                    ),
                  ),
                  if (icon != null) ...[
                    const SizedBox(width: 12),
                    icon!,
                  ],
                ],
              ),
      ),
    );
  }
}
