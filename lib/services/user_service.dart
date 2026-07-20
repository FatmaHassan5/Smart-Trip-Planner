import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';

class UserService {
  UserService._();

  static final _db = FirebaseFirestore.instance;
  static const _collection = 'users';

  /// حفظ بيانات المستخدم في Firestore بعد الـ Sign Up
  static Future<void> saveUser(UserModel user) async {
    await _db
        .collection(_collection)
        .doc(user.uid)
        .set(user.toFirestore());
  }

  /// جلب بيانات المستخدم من Firestore بعد الـ Login
  static Future<UserModel?> getUser(String uid) async {
    final doc = await _db.collection(_collection).doc(uid).get();
    if (!doc.exists || doc.data() == null) return null;
    return UserModel.fromFirestore(uid, doc.data()!);
  }

  /// ✅ جديد — تحديث الـ favorites في Firestore بس (من غير ما تكتب كل البيانات)
  static Future<void> updateFavorites(String uid, List<String> ids) async {
    await _db
        .collection(_collection)
        .doc(uid)
        .update({'favoriteIds': ids});
  }

  /// ✅ جديد — جلب الـ favorites بس
  static Future<List<String>> getFavorites(String uid) async {
    final doc = await _db.collection(_collection).doc(uid).get();
    if (!doc.exists || doc.data() == null) return [];
    return List<String>.from(doc.data()!['favoriteIds'] as List? ?? []);
  }
}