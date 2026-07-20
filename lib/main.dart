import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:firebase_core/firebase_core.dart';
import 'core/app_locale.dart';
import 'routes/app_routes.dart';
import 'theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: ".env");
  await Firebase.initializeApp();

  // ✅ تحميل اللغة المحفوظة قبل ما نشغل التطبيق، عشان أول فريم يتعرض
  // يكون فيه اللغة الصحيحة من البداية من غير "فلاش" بالإنجليزي الأول.
  await LocaleController.instance.load();

  runApp(const TravelApp());
}

class TravelApp extends StatelessWidget {
  const TravelApp({super.key});

  @override
  Widget build(BuildContext context) {
    // ✅ AnimatedBuilder بيسمع لـ LocaleController، فلما اليوزر يغيّر
    // اللغة من شاشة الإعدادات، الـ Directionality (RTL/LTR) بتتحدث
    // فورًا لكل التطبيق من غير الحاجة لإعادة فتحه.
    return AnimatedBuilder(
      animation: LocaleController.instance,
      builder: (context, _) {
        return Directionality(
          textDirection: LocaleController.instance.textDirection,
          child: MaterialApp(
            title: 'Smart Trip Planner',
            debugShowCheckedModeBanner: false,
            theme: ThemeData(
              useMaterial3: true,
              brightness: Brightness.dark,
              scaffoldBackgroundColor: AppColors.background,
              colorScheme: ColorScheme.fromSeed(
                seedColor: AppColors.accent,
                brightness: Brightness.dark,
                surface: AppColors.background,
              ),
              splashFactory: InkRipple.splashFactory,
            ),
            initialRoute: AppRoutes.splash,
            routes: AppRoutes.routes,
          ),
        );
      },
    );
  }
}