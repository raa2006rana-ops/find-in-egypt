import 'dart:convert';
import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/report.dart';

/// كل التعامل مع Firestore للبلاغات والإشعارات وطلبات المساعدة
class ReportService {
  final _db = FirebaseFirestore.instance;
  User get _user => FirebaseAuth.instance.currentUser!;

  CollectionReference<Map<String, dynamic>> get _reports => _db.collection('reports');

  /// كل البلاغات (الأحدث الأول) - بتتحدث لحظياً
  Stream<List<Report>> allReports({int limit = 200}) => _reports
      .orderBy('createdAt', descending: true)
      .limit(limit)
      .snapshots()
      .map((s) => s.docs.map(Report.fromDoc).toList());

  /// بلاغات المستخدم الحالي (الترتيب بيتم هنا في التطبيق عشان منحتاجش Index)
  Stream<List<Report>> myReports() => _reports.where('userId', isEqualTo: _user.uid).snapshots().map((s) {
        final l = s.docs.map(Report.fromDoc).toList();
        l.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        return l;
      });

  Stream<Report> report(String id) => _reports.doc(id).snapshots().map(Report.fromDoc);

  /// إنشاء بلاغ جديد + إشعار + مطابقات محتملة
  Future<void> create({
    required String type, required String itemName, required String category,
    required String description, required String governorate, required String city,
    required DateTime date, Uint8List? image,
  }) async {
    final ref = await _reports.add({
      'type': type,
      'itemName': itemName,
      'category': category,
      'description': description,
      'governorate': governorate,
      'city': city,
      'date': Timestamp.fromDate(date),
      'imageB64': image == null ? null : base64Encode(image),
      'userId': _user.uid,
      'userName': _user.displayName ?? '',
      'userEmail': _user.email ?? '',
      'status': 0,
      'createdAt': FieldValue.serverTimestamp(),
    });
    await notify('Report Created', 'Your ${type == 'lost' ? 'lost' : 'found'} report "$itemName" was submitted.', ref.id);
    // مطابقة بسيطة: بلاغات من النوع المعاكس في نفس القسم
    final other = type == 'lost' ? 'found' : 'lost';
    final snap = await _reports.where('type', isEqualTo: other).where('category', isEqualTo: category).limit(5).get();
    if (snap.docs.isNotEmpty) {
      await notify('Potential Match Found', 'We found ${snap.docs.length} possible match(es) for "$itemName".', ref.id);
    }
  }

  /// المطابقات المحتملة لبلاغ
  Stream<List<Report>> matchesFor(Report r) => _reports
      .where('type', isEqualTo: r.isLost ? 'found' : 'lost')
      .where('category', isEqualTo: r.category)
      .limit(10)
      .snapshots()
      .map((s) {
        final l = s.docs.map(Report.fromDoc).where((m) => m.status < 3).toList(); // المحلولة مش بتظهر
        // ترتيب بالأقرب: نفس المحافظة + كلمات مشتركة في الاسم
        int score(Report m) {
          var p = 0;
          if (m.governorate.isNotEmpty && m.governorate == r.governorate) p += 2;
          if (m.city.isNotEmpty && m.city.toLowerCase() == r.city.toLowerCase()) p += 1;
          final a = r.itemName.toLowerCase().split(RegExp(r'\s+'));
          final b = m.itemName.toLowerCase().split(RegExp(r'\s+'));
          if (a.any((w) => w.length > 2 && b.contains(w))) p += 3;
          return p;
        }
        l.sort((x, y) => score(y).compareTo(score(x)));
        return l;
      });

  /// تعديل بلاغ موجود (صاحبه بس، بتحميه Firestore Rules)
  Future<void> update(String id, {
    required String itemName, required String category, required String description,
    required String governorate, required String city, required DateTime date, Uint8List? image,
  }) => _reports.doc(id).update({
        'itemName': itemName,
        'category': category,
        'description': description,
        'governorate': governorate,
        'city': city,
        'date': Timestamp.fromDate(date),
        'imageB64': image == null ? null : base64Encode(image),
      });

  Future<void> setStatus(String id, int status) => _reports.doc(id).update({'status': status});
  Future<void> delete(String id) => _reports.doc(id).delete();

  // ---------- الإشعارات ----------
  CollectionReference<Map<String, dynamic>> get _notes =>
      _db.collection('users').doc(_user.uid).collection('notifications');

  Future<void> notify(String title, String body, [String? reportId]) =>
      _notes.add({'title': title, 'body': body, 'reportId': reportId, 'createdAt': FieldValue.serverTimestamp()});

  Stream<List<Map<String, dynamic>>> notifications() => _notes
      .orderBy('createdAt', descending: true)
      .limit(50)
      .snapshots()
      .map((s) => s.docs.map((d) => d.data()).toList());

  /// عدد الإشعارات اللي لسه مش مقروءة (اللي مفيهاش read=true)
  Stream<int> unreadCount() => _notes
      .orderBy('createdAt', descending: true)
      .limit(50)
      .snapshots()
      .map((s) => s.docs.where((d) => d.data()['read'] != true).length);

  /// بنعلّم كل الإشعارات كمقروءة لما المستخدم يفتح شاشة Notifications
  Future<void> markAllRead() async {
    final s = await _notes.orderBy('createdAt', descending: true).limit(50).get();
    final unread = s.docs.where((d) => d.data()['read'] != true).toList();
    if (unread.isEmpty) return;
    final b = _db.batch();
    for (final d in unread) {
      b.update(d.reference, {'read': true});
    }
    await b.commit();
  }

  /// إشعار لمستخدم تاني (مثلاً فريق قبل طلب البحث)
  Future<void> notifyUser(String uid, String title, String body) =>
      _db.collection('users').doc(uid).collection('notifications').add({'title': title, 'body': body, 'createdAt': FieldValue.serverTimestamp()});
}
