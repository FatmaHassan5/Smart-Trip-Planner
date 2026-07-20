import 'package:flutter/material.dart';
import '../screens/splash_screen.dart';
import '../screens/onboarding_screen.dart';
import '../screens/sign_in.dart';
import '../screens/sign_up.dart';
import '../screens/main_shell.dart';

/// Central place for every named route in the app.
/// Order of the flow: Splash -> Onboarding -> Sign In -> Sign Up -> Home
///
/// ✅ تغيير مهم: AppRoutes.home بقى بيفتح MainShell بدل HomeScreen
/// مباشرة. MainShell هو اللي شايل الـ bottom nav وكل التابات
/// (Home/Search/AI Planner/Favorites/Profile) جواه. ده اللي يضمن إن
/// التنقل بين التابات يبقى تبديل (IndexedStack) مش push/pop متراكم.
///
/// ملحوظة: شيلنا route مستقل لـ "aiPlanner" لإن AI Planner بقى تاب
/// جوه MainShell نفسه، مش شاشة منفصلة محتاجة route بتاعها — لو فتحتيها
/// بـ Navigator.pushNamed(AppRoutes.aiPlanner) في مكان قديم، استخدمي
/// التاب بدلها أو افتحي MainShell مع التاب المطلوب.
class AppRoutes {
  AppRoutes._();

  static const splash = '/';
  static const onboarding = '/onboarding';
  static const signIn = '/sign-in';
  static const signUp = '/sign-up';
  static const home = '/home';

  static Map<String, WidgetBuilder> get routes => {
        splash: (_) => const SplashScreen(),
        onboarding: (_) => const OnboardingScreen(),
        signIn: (_) => const SignInScreen(),
        signUp: (_) => const SignUpScreen(),
        home: (_) => const MainShell(),
      };
}