import 'package:flutter/material.dart';

import '../models/onboarding_model.dart';
import '../routes/app_routes.dart';
import '../widgets/dot_indicator.dart';
import '../widgets/onboarding_page.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();

  int _currentPage = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _goToSignIn() {
    Navigator.of(context).pushReplacementNamed(AppRoutes.signIn);
  }

  void _previousPage() {
    _controller.previousPage(
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeInOut,
    );
  }

  void _nextPage() {
    _controller.nextPage(
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeInOut,
    );
  }

  void _goToPage(int index) {
    _controller.animateToPage(
      index,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isLastPage = _currentPage == onboardingPages.length - 1;

    return Scaffold(
      // كان لون كحلي صريح (0xFF0B1220) — بدّلناه بنفس البنفسجي الغامق
      // المستخدم في SearchHotelsScreen و FavoritesScreen.
      backgroundColor: const Color(0xFF120A1F),
      body: Stack(
        children: [
          // Pages
          PageView.builder(
            controller: _controller,
            itemCount: onboardingPages.length,
            onPageChanged: (index) {
              setState(() {
                _currentPage = index;
              });
            },
            itemBuilder: (context, index) {
              return OnboardingPage(
                data: onboardingPages[index],
              );
            },
          ),

          // Top Bar
          // ✅ تم حذف لوجو "VoyageAI" بناءً على الطلب، وأصبح زرار
          // "Skip" لوحده على يمين الشاشة (end بدل spaceBetween).
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 24,
                vertical: 8,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: _goToSignIn,
                    child: Text(
                      "Skip",
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.7),
                        fontSize: 15,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // زرار الرجوع (يظهر فوق المحتوى لو الصفحة محتاجاه)
          if (onboardingPages[_currentPage].showBackButton)
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.only(top: 56, left: 12),
                child: IconButton(
                  onPressed: _previousPage,
                  icon: const Icon(
                    Icons.arrow_back_ios_new,
                    color: Colors.white,
                    size: 18,
                  ),
                ),
              ),
            ),

          // Bottom Section: Dots + الزرار
          Positioned(
            left: 24,
            right: 24,
            bottom: 36,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DotIndicator(
                  currentIndex: _currentPage,
                  count: onboardingPages.length,
                  onTap: _goToPage,
                ),

                const SizedBox(height: 20),

                Container(
                  width: double.infinity,
                  height: 58,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFA855F7).withOpacity(0.35),
                        blurRadius: 30,
                        spreadRadius: 1,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: ElevatedButton(
                    onPressed: isLastPage ? _goToSignIn : _nextPage,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFC9A6FF),
                      shadowColor: Colors.transparent,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          isLastPage ? 'Get Started' : 'Next Step',
                          style: const TextStyle(
                            color: Color(0xFF1B1240),
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(
                          Icons.arrow_forward,
                          color: Color(0xFF1B1240),
                          size: 18,
                        ),
                      ],
                    ),
                  ),
                ),

                if (isLastPage) ...[
                  const SizedBox(height: 16),
                  Text(
                    'VOYAGEAI',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.3),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 2,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}