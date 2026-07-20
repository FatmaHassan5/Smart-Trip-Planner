import 'dart:io';
import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import '../data/app_data.dart';
import '../data/profile_image_controller.dart';

/// UserAvatar
///
/// Widget مشتركة بتعرض صورة بروفايل اليوزر في كل الشاشات (Home Top
/// Bar, Search Hotels, Favorites...). بتستمع لـ ProfileImageController
/// فلو اليوزر غيّر صورته من شاشة Profile، كل النسخ المعروضة من
/// UserAvatar في الشاشات التانية بتتحدث فورًا تلقائيًا.
///
/// لو مفيش صورة مختارة (أو الملف اختفى من الجهاز)، بترجع للأفاتار
/// الافتراضي القديم (AppData.avatarImage) كـ fallback، فمفيش أي
/// تغيير في الشاشات اللي معملتش تعديل صورة لسه.
class UserAvatar extends StatelessWidget {
  final double size;
  final Color borderColor;
  final double borderWidth;

  const UserAvatar({
    super.key,
    this.size = 46,
    this.borderColor = AppColors.purpleLight,
    this.borderWidth = 2,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: ProfileImageController.instance,
      builder: (context, _) {
        final path = ProfileImageController.instance.imagePath;
        final hasCustomImage = path != null && File(path).existsSync();

        return Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: borderColor, width: borderWidth),
          ),
          child: ClipOval(
            child: hasCustomImage
                ? Image.file(
                    File(path),
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => _fallback(),
                  )
                : _fallback(),
          ),
        );
      },
    );
  }

  Widget _fallback() {
    return Image.asset(
      AppData.avatarImage,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) => Container(
        color: AppColors.fieldBg,
        alignment: Alignment.center,
        child: Icon(
          Icons.person,
          color: Colors.white54,
          size: size * 0.5,
        ),
      ),
    );
  }
}