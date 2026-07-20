import 'package:flutter/material.dart';

/// Central place for all colors, radii and text styles used across the app.
/// Keeping these here means the whole app's look can be tweaked from one file.
///
/// تم تعديل الألوان هنا عشان تجيب على نفس الطابع البنفسجي الغامق
/// المستخدم في SearchHotelsScreen و FavoritesScreen (core/app_colors.dart)،
/// بدل الرمادي/الأزرق اللي كانت عليه الشاشة قبل كذا.
class AppColors {
  AppColors._();

  // ── Home / general screens ──
  static const Color background = Color(0xFF120A1F); // كحلي بنفسجي غامق
  static const Color elevated = Color(0xFF1A1530); // نفس fieldBg بتاع السيرش
  static const Color elevated2 = Color(0xFF20183A);
  static const Color card = Color(0xFF12101F); // نفس cardBg بتاع السيرش
  static const Color cardBorder = Color(0x33A855F7); // حدود بنفسجي خفيف

  static const Color textPrimary = Color(0xFFF5F6F8);
  static const Color textSecondary = Color(0xFF9A9EA8);
  static const Color textMuted = Color(0xFF6E7280);

  static const Color accent = Color(0xFFA855F7); // بنفسجي بدل الأزرق
  static const Color accentSoft = Color(0x2EA855F7); // 18% accent
  static const Color star = Color(0xFFF5B942);
  static const Color heart = Color(0xFFEF4565);

  // Weather sun / cloud
  static const Color sun = Color(0xFFF5C542);
  static const Color cloud = Color(0xFFCFD6DC);

  static const List<Color> weatherCardGradient = [
    Color(0xFF241A3D),
    Color(0xFF1A1530),
  ];
}

class AppRadius {
  AppRadius._();

  static const double lg = 26;
  static const double md = 18;
  static const double sm = 12;
}

class AppTextStyles {
  AppTextStyles._();

  static const TextStyle greeting = TextStyle(
    fontSize: 13,
    color: AppColors.textSecondary,
  );

  static const TextStyle username = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
  );

  static const TextStyle sectionTitle = TextStyle(
    fontSize: 21,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
  );

  static const TextStyle seeAll = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: AppColors.accent,
  );

  static const TextStyle cityName = TextStyle(
    fontSize: 19,
    fontWeight: FontWeight.w700,
    color: Colors.white,
  );

  static const TextStyle countryName = TextStyle(
    fontSize: 13.5,
    color: Color(0xC7FFFFFF),
  );

  static const TextStyle hotelName = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
  );

  static const TextStyle ratingText = TextStyle(
    fontSize: 13,
    color: AppColors.textSecondary,
  );

  static const TextStyle price = TextStyle(
    fontSize: 17,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
  );

  static const TextStyle priceUnit = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
  );
}