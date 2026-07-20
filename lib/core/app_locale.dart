import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'app_strings.dart';

/// LocaleController
///
/// مسؤول عن حفظ واسترجاع اللغة المختارة، وعن توفير دالة [t] (translate)
/// لكل الشاشات عشان تجيب النص المترجم بمفتاحه. لما اليوزر يغيّر اللغة
/// من شاشة الإعدادات، بننده notifyListeners() فيعيد بناء أي Widget
/// مستمعة للكنترولر ده (عن طريق AnimatedBuilder/ListenableBuilder).
///
/// ✅ ده Singleton واحد للتطبيق كله (زي FavoritesController بالظبط)،
/// عشان نتجنب تعقيد Provider/Riverpod وكل الشاشات تقدر توصله بسهولة.
class LocaleController extends ChangeNotifier {
  LocaleController._internal();
  static final LocaleController instance = LocaleController._internal();

  static const String _prefsKey = 'app_language_code';

  String _languageCode = 'en';
  bool _isLoaded = false;

  String get languageCode => _languageCode;
  bool get isLoaded => _isLoaded;

  /// بيحدد لو اللغة الحالية من اللغات اللي بتتكتب من الشمال لليمين
  /// (عربي فقط دلوقتي) — يستخدم لتحديد Directionality في main.dart.
  bool get isRtl => _languageCode == 'ar';

  TextDirection get textDirection => isRtl ? TextDirection.rtl : TextDirection.ltr;

  /// بيحمّل اللغة المحفوظة من SharedPreferences وقت بدء التطبيق.
  /// لازم تتنادي مرة واحدة في main() قبل runApp.
  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_prefsKey);
    if (saved != null && AppStrings.supportedCodes.contains(saved)) {
      _languageCode = saved;
    }
    _isLoaded = true;
    notifyListeners();
  }

  /// بيغيّر اللغة الحالية ويحفظها، وينادي notifyListeners() عشان كل
  /// الشاشات المستمعة تتحدث فورًا من غير الحاجة لإعادة فتح التطبيق.
  Future<void> setLanguage(String code) async {
    if (!AppStrings.supportedCodes.contains(code) || code == _languageCode) {
      return;
    }
    _languageCode = code;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefsKey, code);
  }

  /// اختصار سريع للترجمة: LocaleController.instance.t('welcomeBack')
  String t(String key) => AppStrings.of(_languageCode, key);
}