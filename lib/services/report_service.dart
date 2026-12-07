import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/app_user.dart';
import '../models/report.dart';

class ReportService {
  ReportService(this._db);

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _col =>
      _db.collection('reports');

  Stream<List<Report>> watchLatest() {
    return _col
        .orderBy('createdAt', descending: true)
        .limit(200)
        .snapshots()
        .map((snap) => snap.docs.map(Report.fromDoc).toList());
  }

  /// بلاغات المستخدم نفسه.
  Stream<List<Report>> watchMine(String uid) {
    return _col.where('ownerId', isEqualTo: uid).snapshots().map((snap) {
      final list = snap.docs.map(Report.fromDoc).toList();
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return list;
    });
  }

  Future<void> create({
    required ReportType type,
    required String title,
    required ReportCategory category,
    required String area,
    required String description,
    required String contactPhone,
    required AppUser owner,
    String? imageBase64,
  }) {
    return _col.add({
      'type': type.name,
      'title': title.trim(),
      'category': category.name,
      'area': area.trim(),
      'description': description.trim(),
      'contactPhone': contactPhone,
      'imageBase64': imageBase64,
      'ownerId': owner.uid,
      'ownerName': owner.name,
      'ownerSince': Timestamp.fromDate(owner.createdAt),
      'status': 'active',
      'createdAt': FieldValue.serverTimestamp(),
    }).timeout(const Duration(seconds: 20));
  }

  Future<void> close(String reportId) {
    return _col.doc(reportId).update({
      'status': 'closed',
      'closedAt': FieldValue.serverTimestamp(),
    });
  }

  /// حذف نهائي (للأدمن).
  Future<void> delete(String reportId) => _col.doc(reportId).delete();
}
