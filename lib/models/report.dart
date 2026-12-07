import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

enum ReportType {
  lost('مفقود'),
  found('موجود');

  const ReportType(this.label);
  final String label;
}

enum ReportCategory {
  phone('موبايلات', Icons.smartphone_outlined),
  wallet('محافظ', Icons.account_balance_wallet_outlined),
  keys('مفاتيح', Icons.vpn_key_outlined),
  papers('أوراق', Icons.description_outlined),
  other('أخرى', Icons.category_outlined);

  const ReportCategory(this.label, this.icon);
  final String label;
  final IconData icon;
}

class Report {
  const Report({
    required this.id,
    required this.type,
    required this.title,
    required this.category,
    required this.area,
    required this.description,
    required this.contactPhone,
    required this.ownerId,
    required this.ownerName,
    required this.ownerSince,
    required this.isClosed,
    required this.createdAt,
    this.imageBase64,
  });

  final String id;
  final ReportType type;
  final String title;
  final ReportCategory category;
  final String area;
  final String description;

  /// بالشكل المحلي: 01012345678
  final String contactPhone;
  final String? imageBase64;
  final String ownerId;
  final String ownerName;
  final DateTime ownerSince;
  final bool isClosed;
  final DateTime createdAt;

  static DateTime _ts(dynamic v) => v is Timestamp ? v.toDate() : DateTime.now();

  factory Report.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? <String, dynamic>{};
    final image = d['imageBase64'];
    return Report(
      id: doc.id,
      type: d['type'] == 'found' ? ReportType.found : ReportType.lost,
      title: (d['title'] ?? '') as String,
      category: ReportCategory.values.firstWhere(
        (c) => c.name == d['category'],
        orElse: () => ReportCategory.other,
      ),
      area: (d['area'] ?? '') as String,
      description: (d['description'] ?? '') as String,
      contactPhone: (d['contactPhone'] ?? '') as String,
      imageBase64: (image is String && image.isNotEmpty) ? image : null,
      ownerId: (d['ownerId'] ?? '') as String,
      ownerName: (d['ownerName'] ?? '') as String,
      ownerSince: _ts(d['ownerSince']),
      isClosed: d['status'] == 'closed',
      createdAt: _ts(d['createdAt']),
    );
  }
}
