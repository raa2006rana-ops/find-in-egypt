import 'dart:convert';
import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';

/// مراحل تتبع البلاغ (Status Tracking)
const statusSteps = ['Report Created', 'Under Review', 'Matched', 'Recovered'];

/// بلاغ واحد (مفقود أو موجود) - بيتحول من/إلى Document في Firestore
class Report {
  final String id, type, itemName, category, description, governorate, city, userId, userName, userEmail;
  final String? imageB64;
  final int status; // 0..3 = index في statusSteps
  final DateTime date, createdAt;

  Report({
    required this.id, required this.type, required this.itemName, required this.category,
    required this.description, required this.governorate, required this.city,
    required this.userId, required this.userName, required this.userEmail,
    required this.status, required this.date, required this.createdAt, this.imageB64,
  });

  bool get isLost => type == 'lost';
  String get statusLabel => status >= 3 ? 'Recovered' : (status == 0 ? 'Open' : statusSteps[status]);
  String get place => [city, governorate].where((e) => e.isNotEmpty).join(', ');
  Uint8List? get imageBytes => imageB64 == null ? null : base64Decode(imageB64!);

  factory Report.fromDoc(DocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data() ?? {};
    DateTime ts(dynamic v) => v is Timestamp ? v.toDate() : DateTime.now();
    return Report(
      id: d.id,
      type: m['type'] ?? 'lost',
      itemName: m['itemName'] ?? '',
      category: m['category'] ?? 'Other',
      description: m['description'] ?? '',
      governorate: m['governorate'] ?? '',
      city: m['city'] ?? '',
      userId: m['userId'] ?? '',
      userName: m['userName'] ?? '',
      userEmail: m['userEmail'] ?? '',
      imageB64: m['imageB64'],
      status: (m['status'] ?? 0) as int,
      date: ts(m['date']),
      createdAt: ts(m['createdAt']),
    );
  }
}
