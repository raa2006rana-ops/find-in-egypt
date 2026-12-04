import 'dart:convert';
import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// بيانات بروفايل المستخدم (محفوظة في Firestore: users/{uid})
class UserProfile {
  final String name, email, phone, governorate, socialLink;
  final String? photoB64;
  const UserProfile({this.name = '', this.email = '', this.phone = '', this.governorate = '', this.socialLink = '', this.photoB64});

  Uint8List? get photoBytes => photoB64 == null || photoB64!.isEmpty ? null : base64Decode(photoB64!);

  /// البروفايل مكتمل = اسم + (رقم موبايل أو لينك سوشيال)
  bool get isComplete => name.trim().isNotEmpty && (phone.trim().isNotEmpty || socialLink.trim().isNotEmpty);

  factory UserProfile.fromMap(Map<String, dynamic>? m, User u) => UserProfile(
        name: (m?['name'] ?? u.displayName ?? '') as String,
        email: (m?['email'] ?? u.email ?? '') as String,
        phone: (m?['phone'] ?? '') as String,
        governorate: (m?['governorate'] ?? '') as String,
        socialLink: (m?['socialLink'] ?? '') as String,
        photoB64: m?['photoB64'] as String?,
      );
}

/// بيانات التواصل اللي بتظهر للناس في Contact Reporter
class ContactInfo {
  final String name, email, phone, socialLink;
  const ContactInfo({this.name = '', this.email = '', this.phone = '', this.socialLink = ''});
}

class ProfileService {
  User get _user => FirebaseAuth.instance.currentUser!;
  DocumentReference<Map<String, dynamic>> get _doc => FirebaseFirestore.instance.collection('users').doc(_user.uid);

  Stream<UserProfile> profile() => _doc.snapshots().map((d) => UserProfile.fromMap(d.data(), _user));

  Future<UserProfile> current() async => UserProfile.fromMap((await _doc.get()).data(), _user);

  /// بيحوّل اللينك لشكل صحيح (يضيف https:// لو ناقصة) أو يرجّع null لو مش لينك
  static String? normalizeLink(String input) {
    var t = input.trim();
    if (t.isEmpty) return '';
    if (!t.startsWith('http://') && !t.startsWith('https://')) t = 'https://$t';
    final u = Uri.tryParse(t);
    if (u == null || u.host.isEmpty || !u.host.contains('.') || u.host.contains(' ')) return null;
    return t;
  }

  /// حفظ البيانات. الصورة: لو null بنسيب القديمة زي ما هي.
  /// بيانات التواصل (اسم + إيميل + موبايل/لينك) بتتنسخ في contacts/{uid} عشان الناس تشوفها.
  Future<void> save({required String name, required String phone, required String governorate, required String socialLink, Uint8List? photo}) async {
    await _user.updateDisplayName(name);
    await _doc.set({
      'name': name,
      'email': _user.email,
      'phone': phone,
      'governorate': governorate,
      'socialLink': socialLink,
      if (photo != null) 'photoB64': base64Encode(photo),
    }, SetOptions(merge: true));
    await saveContact(_user.uid, name: name, email: _user.email ?? '', phone: phone, socialLink: socialLink);
  }

  static Future<void> saveContact(String uid, {required String name, required String email, required String phone, required String socialLink}) =>
      FirebaseFirestore.instance.collection('contacts').doc(uid).set({'name': name, 'email': email, 'phone': phone, 'socialLink': socialLink});

  Future<ContactInfo> contactFor(String uid) async {
    final m = (await FirebaseFirestore.instance.collection('contacts').doc(uid).get()).data();
    return ContactInfo(
      name: (m?['name'] ?? '') as String,
      email: (m?['email'] ?? '') as String,
      phone: (m?['phone'] ?? '') as String,
      socialLink: (m?['socialLink'] ?? '') as String,
    );
  }
}
