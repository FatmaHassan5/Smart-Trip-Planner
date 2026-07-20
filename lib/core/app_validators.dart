import 'package:flutter/material.dart';

class AppValidators {
  AppValidators._();

  static final _emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');

  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) return 'Email is required';
    if (!_emailRegex.hasMatch(value.trim())) return 'Enter a valid email';
    return null;
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) return 'Password is required';
    if (value.length < 8) return 'Min 8 characters required';
    if (!RegExp(r'[A-Z]').hasMatch(value)) return 'Must contain uppercase letter';
    return null;
  }

  static String? Function(String?) confirmPassword(TextEditingController passwordController) {
    return (String? value) {
      if (value == null || value.isEmpty) return 'Please confirm your password';
      if (value != passwordController.text) return 'Passwords do not match';
      return null;
    };
  }


  static String? city(String? value) {
    if (value == null || value.trim().isEmpty) return 'City is required';
    if (value.trim().length < 2) return 'Enter a valid city name';
    if (!RegExp(r'^[a-zA-Z\u0600-\u06FF\s]+$').hasMatch(value.trim())) {
      return 'City name can only contain letters';
    }
    return null;
  }
}