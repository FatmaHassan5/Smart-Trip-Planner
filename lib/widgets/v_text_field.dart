import 'package:flutter/material.dart';
import '../core/app_colors.dart';

/// TextField مشترك بين Login و Register
class VTextField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final IconData prefixIcon;
  final TextInputType keyboardType;
  final bool obscureText;
  final Widget? suffixIcon;
  final String? Function(String?)? validator;

  const VTextField({
    super.key,
    required this.controller,
    required this.hint,
    required this.prefixIcon,
    this.keyboardType = TextInputType.text,
    this.obscureText = false,
    this.suffixIcon,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      validator: validator,
      style: const TextStyle(color: AppColors.white, fontSize: 15),
      cursorColor: AppColors.purpleLight,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: AppColors.hint, fontSize: 15),
        prefixIcon: Icon(prefixIcon, color: AppColors.label, size: 20),
        suffixIcon: suffixIcon,
        filled: true,
        fillColor: AppColors.fieldBg,
        errorStyle: const TextStyle(color: AppColors.errorColor, fontSize: 12),
        border:            _border(AppColors.fieldBorder),
        enabledBorder:     _border(AppColors.fieldBorder),
        focusedBorder:     _border(AppColors.focusBorder, width: 1.5),
        errorBorder:       _border(AppColors.errorColor),
        focusedErrorBorder:_border(AppColors.errorColor, width: 1.5),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      ),
    );
  }

  OutlineInputBorder _border(Color color, {double width = 1.0}) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: color, width: width),
    );
  }
}
