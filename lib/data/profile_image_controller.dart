import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// ProfileImageController
///
/// مسؤول عن حفظ واسترجاع مسار صورة البروفايل المختارة من جهاز
/// اليوزر (عن طريق image_picker). بنحفظ الـ path في SharedPreferences
/// بمفتاح يحتوي على uid اليوزر، عشان كل يوزر تفضل له صورته الخاصة لو
/// أكتر من حساب بيسجل دخول على نفس الجهاز.
///
/// ملحوظة: دي تخزين محلي بسيط (على الجهاز بس) — لو اليوزر مسح
/// الكاش أو بدّل جهاز، الصورة هتختفي وهيرجع للأفاتار الافتراضي. لو
/// عايزة الصورة تتحفظ بشكل دائم على كل الأجهزة، الخطوة الجاية تكون
/// رفعها على Firebase Storage بدل التخزين المحلي.
class ProfileImageController extends ChangeNotifier {
  ProfileImageController._internal();
  static final ProfileImageController instance = ProfileImageController._internal();

  static const String _prefsPrefix = 'profile_image_path_';

  String? _imagePath;
  bool _isLoaded = false;
  String? _loadedForUid;

  /// مسار الصورة الحالية، أو null لو مفيش صورة محفوظة (يبقى يتعرض
  /// الأفاتار الافتراضي بدلها).
  String? get imagePath => _imagePath;

  bool get hasImage => _imagePath != null && File(_imagePath!).existsSync();

  /// بيحمّل مسار الصورة المحفوظة لليوزر ده (uid) من SharedPreferences.
  /// لازم تتنادي أول ما نعرف uid اليوزر (في initState بتاع الشاشة).
  Future<void> loadForUser(String uid) async {
    if (_isLoaded && _loadedForUid == uid) return;

    final prefs = await SharedPreferences.getInstance();
    _imagePath = prefs.getString('$_prefsPrefix$uid');
    _isLoaded = true;
    _loadedForUid = uid;
    notifyListeners();
  }

  /// بيحفظ مسار صورة جديدة لليوزر ده، وينادي notifyListeners() عشان
  /// كل الشاشات اللي بتعرض الأفاتار (Home, Profile, Search...) تتحدث
  /// فورًا من غير الحاجة لإعادة فتح التطبيق.
  Future<void> setImage(String uid, String path) async {
    _imagePath = path;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('$_prefsPrefix$uid', path);
  }

  /// بيشيل الصورة المحفوظة ويرجع للأفاتار الافتراضي.
  Future<void> removeImage(String uid) async {
    _imagePath = null;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('$_prefsPrefix$uid');
  }
}