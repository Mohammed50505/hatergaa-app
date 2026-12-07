import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../core/utils.dart';
import '../models/app_user.dart';


class AuthService {
  AuthService(this._auth, this._db);

  final FirebaseAuth _auth;
  final FirebaseFirestore _db;

  DocumentReference<Map<String, dynamic>> _userDoc(String uid) =>
      _db.collection('users').doc(uid);

  String _tenDigits(String phone) {
    final ten = AppUtils.normalizeEgyptPhone(phone);
    if (ten == null) {
      throw FirebaseAuthException(code: 'invalid-email');
    }
    return ten;
  }

  Future<void> register({
    required String name,
    required String phone,
    required String governorate,
    required String password,
  }) async {
    final ten = _tenDigits(phone);
    final cred = await _auth.createUserWithEmailAndPassword(
      email: AppUtils.phoneToEmail(ten),
      password: password,
    );
    final user = cred.user!;
    await _userDoc(user.uid).set({
      'name': name.trim(),
      'phone': AppUtils.accountPhone(ten),
      'governorate': governorate,
      'role': 'user',
      'blocked': false,
      'createdAt': FieldValue.serverTimestamp(),
    });
    await user.updateDisplayName(name.trim());
  }

  Future<void> login({required String phone, required String password}) async {
    final ten = _tenDigits(phone);
    await _auth.signInWithEmailAndPassword(
      email: AppUtils.phoneToEmail(ten),
      password: password,
    );
  }

  Future<void> signOut() => _auth.signOut();

  Stream<AppUser?> watchProfile(String uid) {
    return _userDoc(uid).snapshots().map(
          (snap) => snap.exists ? AppUser.fromDoc(snap) : null,
        );
  }

  Future<void> updateProfile({
    required String uid,
    required String name,
    required String governorate,
  }) async {
    await _userDoc(uid).set(
      {'name': name.trim(), 'governorate': governorate},
      SetOptions(merge: true),
    );
    await _auth.currentUser?.updateDisplayName(name.trim());
  }

  Stream<List<AppUser>> watchAllUsers() {
    return _db.collection('users').snapshots().map((snap) {
      final list = snap.docs.map(AppUser.fromDoc).toList();
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return list;
    });
  }

  Future<void> setBlocked(String uid, bool blocked) {
    return _userDoc(uid).update({'blocked': blocked});
  }
}
