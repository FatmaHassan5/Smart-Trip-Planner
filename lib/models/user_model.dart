import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String uid;
  final String name;
  final String email;
  final String phone;
  final String country;
  final String city;
  final DateTime? createdAt;
  final List<String> favoriteIds; // ✅ جديد

  const UserModel({
    required this.uid,
    required this.name,
    required this.email,
    required this.phone,
    required this.country,
    required this.city,
    this.createdAt,
    this.favoriteIds = const [], // ✅ جديد
  });

  /// من Firestore document
  factory UserModel.fromFirestore(String uid, Map<String, dynamic> data) {
    return UserModel(
      uid: uid,
      name: data['name'] as String? ?? '',
      email: data['email'] as String? ?? '',
      phone: data['phone'] as String? ?? '',
      country: data['country'] as String? ?? '',
      city: data['city'] as String? ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
      favoriteIds: List<String>.from(data['favoriteIds'] as List? ?? []), // ✅ جديد
    );
  }

  /// لحفظ الداتا في Firestore
  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'email': email,
      'phone': phone,
      'country': country,
      'city': city,
      'createdAt': Timestamp.now(),
      'favoriteIds': favoriteIds, // ✅ جديد
    };
  }
}