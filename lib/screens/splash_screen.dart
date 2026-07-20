import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../routes/app_routes.dart';

/// SplashScreen
///
/// مطابقة للديزاين بالظبط: خلفية بنفسجي gradient + نقط متناثرة،
/// الشعار جوه دايرة غامقة، بادچ الكومباس على حافة الدايرة، العنوان،
/// الـ tagline، وخط متوهج + "Initializing Journey..." تحت.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _floatingAnimation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _floatingAnimation = Tween<double>(begin: -10, end: 10).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );

    Timer(const Duration(seconds: 3), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacementNamed(AppRoutes.onboarding);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: Stack(
        children: [
          // ✅ خلفية Gradient بنفسجي (فاتح فوق المنتصف -> غامق تحت)
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xFF6850A8), // فاتح فوق
                    Color(0xFF4B3590), // وسط
                    Color(0xFF2E1F5E), // تحت المنتصف
                    Color(0xFF1B1240), // تحت خالص
                  ],
                  stops: [0.0, 0.35, 0.7, 1.0],
                ),
              ),
            ),
          ),

          // ✅ نقط/نجوم متناثرة
          Positioned.fill(
            child: CustomPaint(
              size: size,
              painter: _StarsPainter(),
            ),
          ),

          // ✅ المحتوى
          SafeArea(
            child: Column(
              children: [
                const Spacer(flex: 3),

                // الشعار + بادچ الكومباس
                AnimatedBuilder(
                  animation: _controller,
                  builder: (context, child) {
                    return Transform.translate(
                      offset: Offset(0, _floatingAnimation.value),
                      child: child,
                    );
                  },
                  child: SizedBox(
                    width: 300,
                    height: 300,
                    child: Stack(
                      alignment: Alignment.center,
                      clipBehavior: Clip.none,
                      children: [
                        // Glow كبير خلف اللوجو
                        Container(
                          width: 220,
                          height: 220,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFFB388FF).withOpacity(0.45),
                                blurRadius: 90,
                                spreadRadius: 20,
                              ),
                              BoxShadow(
                                color: const Color(0xFF80D8FF).withOpacity(0.35),
                                blurRadius: 120,
                                spreadRadius: 30,
                              ),
                            ],
                          ),
                        ),

                        // اللوجو
                        Image.asset(
                          "assets/images/logo splash.png",
                          width: 260,
                          height: 260,
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) =>
                              const Icon(Icons.explore,
                                  color: Colors.white, size: 120),
                        ),

                        // كومباس زجاجي
                        Positioned(
                          right: 18,
                          bottom: 35,
                          child: Container(
                            width: 65,
                            height: 65,
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: Colors.white.withOpacity(0.3),
                              ),
                            ),
                            child: const Icon(
                              Icons.explore,
                              color: Colors.white,
                              size: 28,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const Spacer(flex: 3),

                // العنوان
                const Text(
                  'Smart Trip',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 38,
                    fontWeight: FontWeight.w700,
                    height: 1.15,
                  ),
                ),
                const Text(
                  'Planner',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Color(0xFF8FC4FF),
                    fontSize: 38,
                    fontWeight: FontWeight.w700,
                    height: 1.15,
                  ),
                ),

                const SizedBox(height: 16),

                // Tagline مع الخطوط الجانبية
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 40),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 22,
                        height: 1,
                        color: Colors.white.withOpacity(0.4),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        'EXPLORE • DREAM •\nDISCOVER',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.85),
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 1.8,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Container(
                        width: 22,
                        height: 1,
                        color: Colors.white.withOpacity(0.4),
                      ),
                    ],
                  ),
                ),

                const Spacer(flex: 3),

                // خط متوهج رأسي
                Container(
                  width: 2,
                  height: 32,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(2),
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.white.withOpacity(0.0),
                        Colors.white.withOpacity(0.8),
                      ],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF8FC4FF).withOpacity(0.6),
                        blurRadius: 8,
                        spreadRadius: 1,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 18),

                Text(
                  'Initializing Journey...',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.65),
                    fontSize: 13,
                  ),
                ),

                const SizedBox(height: 40),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// نقط/نجوم بيضا متناثرة عشوائياً بس ثابتة (seed محدد) عشان متتغيرش كل rebuild
class _StarsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final random = Random(7); // seed ثابت
    final paint = Paint()..color = Colors.white.withOpacity(0.55);

    for (int i = 0; i < 28; i++) {
      final dx = random.nextDouble() * size.width;
      final dy = random.nextDouble() * size.height;
      final radius = random.nextDouble() * 1.2 + 0.6;
      canvas.drawCircle(Offset(dx, dy), radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
