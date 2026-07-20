import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/hotels.dart';
import '../services/user_service.dart';

class FavoritesController extends ChangeNotifier {
  FavoritesController._internal();
  static final FavoritesController instance = FavoritesController._internal();

  final Set<String> _favoriteIds = {};
  bool _loaded = false;

  bool isFavorite(String hotelId) => _favoriteIds.contains(hotelId);
  int get count => _favoriteIds.length;
  bool get isLoaded => _loaded;

  // ✅ استدعي دي بعد الـ login أو أول ما التطبيق يفتح
  Future<void> loadFromFirestore() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    final ids = await UserService.getFavorites(uid);
    _favoriteIds
      ..clear()
      ..addAll(ids);
    _loaded = true;
    notifyListeners();
  }

  // ✅ مسح الـ favorites لما اليوزر يعمل sign out
  void clear() {
    _favoriteIds.clear();
    _loaded = false;
    notifyListeners();
  }

  // ✅ toggle بيحدث الـ UI فورًا وبيحفظ في Firestore في الخلفية
  Future<void> toggle(String hotelId) async {
    if (_favoriteIds.contains(hotelId)) {
      _favoriteIds.remove(hotelId);
    } else {
      _favoriteIds.add(hotelId);
    }
    notifyListeners();

    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid != null) {
      await UserService.updateFavorites(uid, _favoriteIds.toList());
    }
  }

  /// بيرجع كل الفنادق المفضلة من أي قايمة فنادق متبعتلها
  List<Hotel> filterFavorites(List<Hotel> hotels) =>
      hotels.where((h) => _favoriteIds.contains(h.id)).toList();
}