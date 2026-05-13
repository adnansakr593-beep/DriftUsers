// ignore_for_file: deprecated_member_use
import 'package:drift_app/helper/const.dart';
import 'package:flutter/material.dart';

class CustomButtom extends StatefulWidget {
  final Color backgroundColor;
  final String text;
  final Widget? icon;
  final void Function()? onTap;
  final Color? textColor;
  final Color? borderColor;
  final double? fontSize;
  final MainAxisAlignment? mainAxisAlignment;
  const CustomButtom({
    super.key,
    required this.backgroundColor,
    required this.text,
    this.icon,
    this.onTap,
    this.borderColor,
    this.fontSize,
    this.textColor,
    this.mainAxisAlignment,
  });

  @override
  State<CustomButtom> createState() => _CustomButtomState();
}

class _CustomButtomState extends State<CustomButtom> {
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return GestureDetector(
      onTap: widget.onTap,
      child: Container(
        height: 55,
        decoration: BoxDecoration(
            boxShadow: [
              BoxShadow(
                  color: colors.background.withOpacity(0.5),
                  blurStyle: BlurStyle.inner),
            ],
            borderRadius: BorderRadius.circular(22),
            color: colors.onSurface.withOpacity(0.15),
            border: Border.all(
              color: colors.onBackground.withOpacity(0.4),
              width: 1.5,
            )),
        child: Row(
          mainAxisAlignment:
              widget.mainAxisAlignment ?? MainAxisAlignment.center,
          children: [
            Text(
              widget.text,
              style: TextStyle(
                color: widget.textColor ?? colors.onSurface,
                fontSize: widget.fontSize ?? 25,
                fontWeight: FontWeight.bold,
                letterSpacing: 1,
                fontFamily: fontFamily,
              ),
            ),
            if (widget.icon != null) ...[
              const SizedBox(width: 15),
              widget.icon!,
            ],
          ],
        ),
      ),
    );
  }
}
