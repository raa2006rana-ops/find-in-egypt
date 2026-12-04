import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'profile_service.dart';

/// كل كلام Firebase Auth في مكان واحد، والشاشات بتنده عليه بس.
class AuthService {
  final _auth = FirebaseAuth.instance;
  final _db = FirebaseFirestore.instance;

  /// بيراقب حالة المستخدم: لو null يبقى مش مسجل دخول
  Stream<User?> get userChanges => _auth.authStateChanges();
  User? get currentUser => _auth.currentUser;

  /// الدخول بإيميل وباسورد
  Future<void> login(String email, String password) async {
    await _auth.signInWithEmailAndPassword(email: email.trim(), password: password);
  }

  /// إنشاء حساب جديد + حفظ بياناته في Firestore (collection اسمه users)
  Future<void> signUp(String name, String email, String password, {String phone = '', String socialLink = ''}) async {
    final cred = await _auth.createUserWithEmailAndPassword(
        email: email.trim(), password: password);
    await cred.user!.updateDisplayName(name.trim());
    await _saveUser(cred.user!, name.trim(), phone: phone, socialLink: socialLink);
    await ProfileService.saveContact(cred.user!.uid, name: name.trim(), email: cred.user!.email ?? '', phone: phone, socialLink: socialLink);
  }

  /// الدخول بجوجل
  Future<void> google() async {
    final provider = GoogleAuthProvider();
    final cred = kIsWeb
        ? await _auth.signInWithPopup(provider)
        : await _auth.signInWithProvider(provider);
    if (cred.additionalUserInfo?.isNewUser ?? false) {
      await _saveUser(cred.user!, cred.user!.displayName ?? '');
    }
  }

  Future<void> resetPassword(String email) =>
      _auth.sendPasswordResetEmail(email: email.trim());

  /// تعديل الاسم (في Auth وفي Firestore)
  Future<void> updateName(String name) async {
    final u = _auth.currentUser!;
    await u.updateDisplayName(name);
    await _db.collection('users').doc(u.uid).set({'name': name}, SetOptions(merge: true));
  }

  Future<void> logout() => _auth.signOut();

  Future<void> _saveUser(User u, String name, {String phone = '', String socialLink = ''}) {
    return _db.collection('users').doc(u.uid).set({
      'name': name,
      'email': u.email,
      'phone': phone,
      'socialLink': socialLink,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  /// رسائل خطأ مفهومة للمستخدم
  static String message(Object e) {
    if (e is FirebaseAuthException) {
      switch (e.code) {
        case 'invalid-email':
          return 'Invalid email';
        case 'user-not-found':
        case 'wrong-password':
        case 'invalid-credential':
          return 'Wrong email or password';
        case 'email-already-in-use':
          return 'This email is already registered';
        case 'weak-password':
          return 'Weak password (at least 6 characters)';
        case 'network-request-failed':
          return 'No internet connection';
      }
      return e.message ?? 'Something went wrong';
    }
    return 'Something went wrong, please try again';
  }
}
