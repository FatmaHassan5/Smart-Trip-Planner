import 'package:flutter/material.dart';

/// Shared "light purple" gradient tokens used across the booking flow,
/// so every screen pulls from the same palette instead of hardcoding colors.
class AppGradients {
  AppGradients._();

  static const List<Color> purple = [
    Color(0xFFE3D2FF), // lightest lilac
    Color(0xFFB89CFA), // mid lavender
    Color(0xFF8A5CF6), // deep purple
  ];

  static const LinearGradient primary = LinearGradient(
    colors: purple,
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const Color background = Color(0xFF0D0B14);
  static const Color panel = Color(0xFF16131F);
  static const Color panelBorder = Color(0x14FFFFFF); // white @ 8% opacity
  static const Color textPrimary = Color(0xFFF5F3FA);
  static const Color textMuted = Color(0xFF9B96AA);
  static const Color accent = Color(0xFFA78BFA);

  /// Paints [child] (a Text or Icon) with the purple gradient.
  /// Used for headings like "Complete your reservation" / "Booking Confirmed!".
  static Widget gradientText(Widget child) {
    return ShaderMask(
      blendMode: BlendMode.srcIn,
      shaderCallback: (bounds) => primary.createShader(
        Rect.fromLTWH(0, 0, bounds.width, bounds.height),
      ),
      child: child,
    );
  }

  /// Decoration for the gradient pill buttons (Confirm Booking, Back to Home).
  static BoxDecoration buttonDecoration({double radius = 16}) {
    return BoxDecoration(
      gradient: primary,
      borderRadius: BorderRadius.circular(radius),
      boxShadow: [
        BoxShadow(
          color: const Color(0xFF8A5CF6).withOpacity(0.35),
          blurRadius: 20,
          offset: const Offset(0, 8),
        ),
      ],
    );
  }
}