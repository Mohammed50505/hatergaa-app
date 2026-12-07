import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/app_user.dart';
import '../models/report.dart';
import '../services/auth_service.dart';
import '../services/report_service.dart';

final firebaseAuthProvider =
    Provider<FirebaseAuth>((ref) => FirebaseAuth.instance);

final firestoreProvider =
    Provider<FirebaseFirestore>((ref) => FirebaseFirestore.instance);

final authServiceProvider = Provider<AuthService>(
  (ref) => AuthService(
      ref.watch(firebaseAuthProvider), ref.watch(firestoreProvider)),
);

final reportServiceProvider = Provider<ReportService>(
  (ref) => ReportService(ref.watch(firestoreProvider)),
);


final authStateProvider = StreamProvider<User?>(
  (ref) => ref.watch(firebaseAuthProvider).authStateChanges(),
);


final profileProvider = StreamProvider<AppUser?>((ref) {
  final user = ref.watch(authStateProvider).valueOrNull;
  if (user == null) return Stream<AppUser?>.value(null);
  return ref.watch(authServiceProvider).watchProfile(user.uid);
});


final allReportsProvider = StreamProvider<List<Report>>((ref) {
  final user = ref.watch(authStateProvider).valueOrNull;
  if (user == null) return Stream<List<Report>>.value(const <Report>[]);
  return ref.watch(reportServiceProvider).watchLatest();
});

/// بلاغات المستخدم الحالي.
final myReportsProvider = StreamProvider<List<Report>>((ref) {
  final user = ref.watch(authStateProvider).valueOrNull;
  if (user == null) return Stream<List<Report>>.value(const <Report>[]);
  return ref.watch(reportServiceProvider).watchMine(user.uid);
});

/// هل المستخدم الحالي أدمن؟
final isAdminProvider = Provider<bool>(
  (ref) => ref.watch(profileProvider).valueOrNull?.isAdmin ?? false,
);

final allUsersProvider = StreamProvider<List<AppUser>>((ref) {
  if (!ref.watch(isAdminProvider))
    return Stream<List<AppUser>>.value(const <AppUser>[]);
  return ref.watch(authServiceProvider).watchAllUsers();
});
