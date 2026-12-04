import 'package:flutter/material.dart';
import '../screens/account_screen.dart';
import 'profile_service.dart';

/// بيتأكد إن بروفايل المستخدم فيه بيانات تواصل قبل ما يعمل بلاغ أو يتواصل مع حد.
/// لو ناقصة بيفتح شاشة "Complete your profile" ومش بيسيبه يكمّل إلا بعد الحفظ.
Future<bool> ensureProfileComplete(BuildContext context) async {
  if ((await ProfileService().current()).isComplete) return true;
  if (!context.mounted) return false;
  await Navigator.push(context, MaterialPageRoute(builder: (_) => const AccountScreen(required: true)));
  return (await ProfileService().current()).isComplete;
}
