import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/utils.dart';

class AppUser {
  const AppUser({
    required this.uid,
    required this.name,
    required this.phone,
    required this.governorate,
    required this.createdAt,
    this.role = 'user',
    this.blocked = false,
  });

  final String uid;
  final String name;


  final String phone;
  final String governorate;
  final DateTime createdAt;


  final String role;


  final bool blocked;

  bool get isAdmin => role == 'admin';
  String get initial => AppUtils.initial(name);
  String get localPhone => AppUtils.localPhone(phone);
  String get displayPhone => AppUtils.formatAccountPhone(phone);

  factory AppUser.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? <String, dynamic>{};
    final ts = d['createdAt'];
    return AppUser(
      uid: doc.id,
      name: (d['name'] ?? '') as String,
      phone: (d['phone'] ?? '') as String,
      governorate: (d['governorate'] ?? '') as String,
      createdAt: ts is Timestamp ? ts.toDate() : DateTime.now(),
      role: (d['role'] ?? 'user') as String,
      blocked: d['blocked'] == true,
    );
  }
}
