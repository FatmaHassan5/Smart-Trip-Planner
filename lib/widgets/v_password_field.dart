import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import 'v_text_field.dart';

/// Password field مع زرار إظهار/إخفاء — reusable في Login و Register
class VPasswordField extends StatefulWidget {
  final TextEditingController controller;
  final String hint;
  final String? Function(String?)? validator;

  const VPasswordField({
    super.key,
    required this.controller,
    this.hint = '••••••••',
    this.validator,
  });

  @override
  State<VPasswordField> createState() => _VPasswordFieldState();
}

class _VPasswordFieldState extends State<VPasswordField> {
  bool _obscure = true;

  @override
  Widget build(BuildContext context) {
    return VTextField(
      controller: widget.controller,
      hint: widget.hint,
      prefixIcon: Icons.lock_outline_rounded,
      obscureText: _obscure,
      suffixIcon: GestureDetector(
        onTap: () => setState(() => _obscure = !_obscure),
        child: Icon(
          _obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
          color: AppColors.label,
          size: 20,
        ),
      ),
      validator: widget.validator,
    );
  }
}
