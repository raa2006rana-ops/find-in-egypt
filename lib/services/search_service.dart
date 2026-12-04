import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'report_service.dart';

/// فريق بحث (حساب واحد = فريق). الأدمن (إنتي) بتفعّله من Firebase بتغيير approved إلى true.
class Team {
  final String id, name, bio, feeNote;
  final List<String> governorates;
  final bool approved;
  Team(this.id, this.name, this.bio, this.feeNote, this.governorates, this.approved);
  factory Team.fromDoc(DocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data() ?? {};
    return Team(d.id, m['name'] ?? '', m['bio'] ?? '', m['feeNote'] ?? '',
        List<String>.from(m['governorates'] ?? const []), m['approved'] == true);
  }
}

/// طلب بحث عن حاجة ضايعة. الحالات: open -> offered -> searching -> found / not_found (أو cancelled)
class SearchRequest {
  final String id, userId, userName, item, details, governorate, place, status, teamId, teamName, fee;
  final DateTime createdAt;
  SearchRequest(this.id, this.userId, this.userName, this.item, this.details, this.governorate, this.place,
      this.status, this.teamId, this.teamName, this.fee, this.createdAt);
  factory SearchRequest.fromDoc(DocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data() ?? {};
    final t = m['createdAt'];
    return SearchRequest(
      d.id, m['userId'] ?? '', m['userName'] ?? '', m['item'] ?? '', m['details'] ?? '',
      m['governorate'] ?? '', m['place'] ?? '', m['status'] ?? 'open', m['teamId'] ?? '',
      m['teamName'] ?? '', m['fee'] ?? '', t is Timestamp ? t.toDate() : DateTime.now(),
    );
  }
}

String statusLabel(String s) {
  switch (s) {
    case 'open': return 'Waiting for a team';
    case 'offered': return 'Fee offered';
    case 'searching': return 'Searching';
    case 'found': return 'Found';
    case 'not_found': return 'Not found';
    case 'cancelled': return 'Cancelled';
    default: return s;
  }
}

class SearchService {
  final _db = FirebaseFirestore.instance;
  User get _user => FirebaseAuth.instance.currentUser!;
  CollectionReference<Map<String, dynamic>> get _req => _db.collection('searchRequests');
  CollectionReference<Map<String, dynamic>> get _teams => _db.collection('teams');
  final _notes = ReportService();

  List<SearchRequest> _sorted(QuerySnapshot<Map<String, dynamic>> s) =>
      (s.docs.map(SearchRequest.fromDoc).toList()..sort((a, b) => b.createdAt.compareTo(a.createdAt)));

  // ---------- المستخدم ----------
  /// عدد الفرق المعتمدة اللي بتغطي المحافظة
  Future<int> teamCount(String governorate) async {
    final snap = await _teams.where('governorates', arrayContains: governorate).get();
    return snap.docs.map(Team.fromDoc).where((t) => t.approved).length;
  }

  /// بيعمل الطلب وبيبعت إشعار لكل الفرق المعتمدة اللي بتغطي المحافظة. بيرجّع عدد الفرق.
  Future<int> create({required String item, required String details, required String governorate, required String place}) async {
    final snap = await _teams.where('governorates', arrayContains: governorate).get();
    final teams = snap.docs.map(Team.fromDoc).where((t) => t.approved && t.id != _user.uid).toList();
    if (teams.isEmpty) return 0; // مفيش فريق بيغطي المحافظة: مانعملش طلب
    await _req.add({
      'userId': _user.uid,
      'userName': _user.displayName ?? '',
      'item': item,
      'details': details,
      'governorate': governorate,
      'place': place,
      'status': 'open',
      'teamId': '',
      'teamName': '',
      'fee': '',
      'createdAt': FieldValue.serverTimestamp(),
    });
    for (final t in teams) {
      await _notes.notifyUser(t.id, 'Search Request', 'New request in $governorate: $item');
    }
    return teams.length;
  }

  Stream<List<SearchRequest>> myRequests() => _req.where('userId', isEqualTo: _user.uid).snapshots().map(_sorted);
  /// null = الطلب اتمسح (اتلغى أو الفريق لقى الحاجة)
  Stream<SearchRequest?> request(String id) => _req.doc(id).snapshots().map((d) => d.exists ? SearchRequest.fromDoc(d) : null);

  Future<void> agreeFee(SearchRequest r) async {
    await _req.doc(r.id).update({'status': 'searching'});
    await _notes.notifyUser(r.teamId, 'Search Request', '${r.userName.isEmpty ? 'The owner' : r.userName} agreed on the fee for: ${r.item}');
  }

  /// المستخدم رفض العرض: الطلب يرجع مفتوح لفرق تانية
  Future<void> declineOffer(SearchRequest r) async {
    await _req.doc(r.id).update({'status': 'open', 'teamId': '', 'teamName': '', 'fee': ''});
    if (r.teamId.isNotEmpty) await _notes.notifyUser(r.teamId, 'Search Request', 'Your offer for "${r.item}" was declined.');
  }

  /// صاحب الطلب يمسح طلب "Not found" بإيده
  Future<void> remove(SearchRequest r) => _req.doc(r.id).delete();

  Future<void> cancel(SearchRequest r) async {
    if (r.teamId.isNotEmpty) await _notes.notifyUser(r.teamId, 'Search Request', 'The request "${r.item}" was cancelled.');
    await _req.doc(r.id).delete(); // الإلغاء بيمسح الطلب تلقائي
  }

  // ---------- الفريق ----------
  Stream<Team?> myTeam() => _teams.doc(_user.uid).snapshots().map((d) => d.exists ? Team.fromDoc(d) : null);

  Future<void> saveTeam({required String name, required String bio, required String feeNote, required List<String> governorates, required bool isNew}) {
    final data = {'name': name, 'bio': bio, 'feeNote': feeNote, 'governorates': governorates};
    if (isNew) return _teams.doc(_user.uid).set({...data, 'approved': false});
    return _teams.doc(_user.uid).update(data);
  }

  /// طلبات جديدة في محافظات الفريق + الطلبات اللي الفريق ماسكها
  Stream<List<SearchRequest>> inbox(Team t) {
    if (t.governorates.isEmpty) return Stream.value([]);
    return _req.where('governorate', whereIn: t.governorates).snapshots().map((s) {
      final l = _sorted(s).where((r) => r.status == 'open' || r.teamId == t.id).toList();
      return l;
    });
  }

  /// أول فريق يقبل ياخد الطلب (transaction عشان اتنين مايقبلوش مع بعض)
  Future<bool> accept(SearchRequest r, Team t, String fee) async {
    final ref = _req.doc(r.id);
    final ok = await _db.runTransaction<bool>((tx) async {
      final snap = await tx.get(ref);
      if ((snap.data()?['status'] ?? '') != 'open') return false;
      tx.update(ref, {'status': 'offered', 'teamId': t.id, 'teamName': t.name, 'fee': fee});
      return true;
    });
    if (ok) await _notes.notifyUser(r.userId, 'Search Request', '${t.name} accepted "${r.item}" and offered: $fee');
    return ok;
  }

  Future<void> finish(SearchRequest r, bool found) async {
    // الإشعار الأول (بيفضل عند صاحب الطلب)، وبعدين لو لقى الحاجة الطلب بيتمسح تلقائي
    await _notes.notifyUser(r.userId, found ? 'Search Request: Found' : 'Search Request', found ? 'Good news! ${r.teamName} found your item: ${r.item}' : '${r.teamName} could not find: ${r.item}');
    if (found) {
      await _req.doc(r.id).delete();
    } else {
      await _req.doc(r.id).update({'status': 'not_found'});
    }
  }
}
