import 'package:flutter/material.dart';
import '../../core/config/app_config.dart';

class AppTextFormField extends StatefulWidget {
  final String? hintText;
  final Widget? prefixIcon;
  final bool isPassword;
  final void Function(String?)? onChanged;
  final String? Function(String?)? validator;
  final Color? fillColor;
  final TextEditingController? controller;
  final double? width;
  final TextInputType? keyboardType;

  const AppTextFormField({
    super.key,
    this.hintText,
    this.prefixIcon,
    this.isPassword = false,
    this.onChanged,
    this.validator,
    this.fillColor,
    this.controller,
    this.width,
    this.keyboardType,
  });

  @override
  State<AppTextFormField> createState() => _AppTextFormFieldState();
}

class _AppTextFormFieldState extends State<AppTextFormField> {
  late bool _obscureText;

  @override
  void initState() {
    super.initState();
    _obscureText = widget.isPassword;
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return SizedBox(
      height: 56,
      width: widget.width ?? 290,
      child: TextFormField(
        controller: widget.controller,
        validator: widget.validator,
        onChanged: widget.onChanged,
        keyboardType: widget.keyboardType,
        style: TextStyle(color: colors.onSurface),
        obscureText: _obscureText,
        cursorColor: colors.onSurface,
        decoration: InputDecoration(
          filled: true,
          fillColor: widget.fillColor,
          hintText: widget.hintText,
          hintStyle: TextStyle(
            color: colors.onSurface,
            fontFamily: AppConfig.fontFamily,
            letterSpacing: 1.2,
          ),
          prefixIcon: widget.prefixIcon,
          prefixIconColor: colors.onSurface,
          suffixIcon: widget.isPassword
              ? IconButton(
                  icon: Icon(
                    _obscureText ? Icons.visibility_off : Icons.visibility,
                    color: colors.onSurface,
                  ),
                  onPressed: () =>
                      setState(() => _obscureText = !_obscureText),
                )
              : null,
          enabledBorder: OutlineInputBorder(
            borderSide: BorderSide(
                color: colors.onSurface.withOpacity(0.7), width: 2),
            borderRadius: BorderRadius.circular(28),
          ),
          focusedBorder: OutlineInputBorder(
            borderSide: BorderSide(color: colors.primary, width: 2),
            borderRadius: BorderRadius.circular(28),
          ),
          errorBorder: OutlineInputBorder(
            borderSide: const BorderSide(color: Colors.red, width: 2),
            borderRadius: BorderRadius.circular(28),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderSide: const BorderSide(color: Colors.red, width: 2),
            borderRadius: BorderRadius.circular(28),
          ),
        ),
      ),
    );
  }
}