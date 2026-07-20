import 'package:flutter/material.dart';
import '../models/onboarding_model.dart';

class OnboardingPage extends StatelessWidget {
  final OnboardingModel data;

  const OnboardingPage({
    super.key,
    required this.data,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      // كان لون كحلي صريح (0xFF0B1220) — بدّلناه بنفس البنفسجي الغامق
      // المستخدم في SearchHotelsScreen و FavoritesScreen.
      color: const Color(0xFF120A1F),
      child: SafeArea(
        child: SingleChildScrollView(
          physics: const NeverScrollableScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(28, 100, 28, 24),
            child: Column(
              children: [
                // الكارت العلوي: لو الصفحة فيها badges بيبقى كارت
                // الفنادق (الصورة جوه دائرة + نجوم + badges)، غير كذلك
                // كارت صورة عادي زي صفحة 1 و 3.
                data.badges.isNotEmpty
                    ? _HotelImageCard(
                        imagePath: data.image!,
                        badges: data.badges,
                      )
                    : _ImageCard(imagePath: data.image!),

                const SizedBox(height: 48),

                // كارت العنوان والوصف
                _InfoCard(
                  title: data.title,
                  description: data.description,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// كارت الصورة الحقيقية (مستخدم في صفحة 1 و 3)
/// حجم مربع صغير نسبيًا، مش full width، مع توهج خفيف حواليه.
class _ImageCard extends StatelessWidget {
  final String imagePath;

  const _ImageCard({required this.imagePath});

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.center,
      children: [
        // كارت ديكور شبحي (outline) وراء الصورة - فوق يمين
        Positioned(
          top: -14,
          right: -22,
          child: Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: Colors.white.withOpacity(0.15)),
            ),
          ),
        ),

        // كارت ديكور شبحي (outline) وراء الصورة - شمال تحت
        Positioned(
          bottom: -14,
          left: -22,
          child: Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: Colors.white.withOpacity(0.15)),
            ),
          ),
        ),

        // الصورة نفسها بحجم مربع صغير مع توهج
        Container(
          width: 230,
          height: 230,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFA855F7).withOpacity(0.18),
                blurRadius: 40,
                spreadRadius: 4,
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Image.asset(
              imagePath,
              fit: BoxFit.cover,
              width: double.infinity,
              height: double.infinity,
              errorBuilder: (context, error, stackTrace) => Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  color: const Color(0xFF1A1530),
                ),
                alignment: Alignment.center,
                child: const Icon(
                  Icons.image_not_supported_outlined,
                  color: Colors.white24,
                  size: 36,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// كارت صفحة الفنادق: مربع بحدود رفيعة، فيه الصورة نفسها جوه
/// (rounded) بدل الدائرة وأيقونة السرير، وفوقها Badges نصية
/// ("Luxury" فوق شمال، "Eco-Friendly" تحت يمين)، ونجوم تقييم
/// outline تحت الصورة. وبره الكارت أيقونتين دائريتين
/// (موجة فوق يمين، ورقة تحت شمال).
class _HotelImageCard extends StatelessWidget {
  final String imagePath;
  final List<String> badges;

  const _HotelImageCard({
    required this.imagePath,
    required this.badges,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.center,
      children: [
        // الكارت الأساسي
        Container(
          width: 230,
          height: 230,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            color: Colors.white.withOpacity(0.02),
            border: Border.all(color: Colors.white.withOpacity(0.12)),
          ),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              // الصورة نفسها بدل الدائرة وأيقونة السرير
              Positioned.fill(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.asset(
                    imagePath,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        color: const Color(0xFF1A1530),
                      ),
                      alignment: Alignment.center,
                      child: const Icon(
                        Icons.image_not_supported_outlined,
                        color: Colors.white24,
                        size: 32,
                      ),
                    ),
                  ),
                ),
              ),

              // تغميق خفيف فوق الصورة عشان الـ Badges والنجوم تبان واضحة
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.black.withOpacity(0.25),
                        Colors.black.withOpacity(0.1),
                        Colors.black.withOpacity(0.45),
                      ],
                    ),
                  ),
                ),
              ),

              // Badge "Luxury" - فوق وشمال جوه الكارت
              if (badges.isNotEmpty)
                Positioned(
                  top: 0,
                  left: 0,
                  child: _Badge(text: badges[0]),
                ),

              // نجوم التقييم تحت في النص
              Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: List.generate(
                      5,
                      (index) => const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 2),
                        child: Icon(
                          Icons.star_outline_rounded,
                          color: Colors.white,
                          size: 16,
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              // Badge "Eco-Friendly" - تحت ويمين، متراكب جزئيًا فوق النجوم
              if (badges.length > 1)
                Positioned(
                  bottom: 6,
                  right: 0,
                  child: _Badge(text: badges[1]),
                ),
            ],
          ),
        ),

        // أيقونة الموجة - دائرة بره الكارت فوق يمين
        Positioned(
          top: -22,
          right: -18,
          child: _CircleIcon(icon: Icons.pool_outlined),
        ),

        // أيقونة الورقة - دائرة بره الكارت تحت شمال
        Positioned(
          bottom: -22,
          left: -18,
          child: _CircleIcon(icon: Icons.eco_outlined),
        ),
      ],
    );
  }
}

class _Badge extends StatelessWidget {
  final String text;

  const _Badge({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFF120A1F).withOpacity(0.85),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.2)),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}

class _CircleIcon extends StatelessWidget {
  final IconData icon;

  const _CircleIcon({required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: const Color(0xFF120A1F),
        border: Border.all(color: Colors.white.withOpacity(0.15)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFA855F7).withOpacity(0.12),
            blurRadius: 12,
            spreadRadius: 1,
          ),
        ],
      ),
      alignment: Alignment.center,
      child: Icon(icon, color: Colors.white.withOpacity(0.9), size: 20),
    );
  }
}

/// كارت العنوان والوصف، بحدود رفيعة شفافة.
class _InfoCard extends StatelessWidget {
  final String title;
  final String description;

  const _InfoCard({
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 28),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        color: Colors.white.withOpacity(0.02),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            description,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white.withOpacity(0.6),
              fontSize: 14,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}