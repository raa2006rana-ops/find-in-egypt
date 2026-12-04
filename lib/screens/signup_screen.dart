import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/profile_service.dart';
import '../theme.dart';
import '../widgets/common.dart';

/// شاشة 3: Sign Up
class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});
  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _pass = TextEditingController();
  final _confirm = TextEditingController();
  final _phone = TextEditingController();
  final _social = TextEditingController();
  final _auth = AuthService();
  bool _loading = false;

  @override
  void dispose() {
    for (final c in [_name, _email, _pass, _confirm, _phone, _social]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _go(Future<void> Function() a) async {
    setState(() => _loading = true);
    try {
      await a();
      if (mounted) Navigator.popUntil(context, (r) => r.isFirst); // AuthGate يوديه Home
    } catch (e) {
      if (mounted) showMsg(context, AuthService.message(e));
    }
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SingleChildScrollView(
          child: Column(children: [
            GradientHeader(
              height: 200,
              child: SafeArea(
                child: Stack(children: [
                  Align(alignment: Alignment.topLeft, child: IconButton(color: Colors.white, icon: const Icon(Icons.arrow_back_ios_new), onPressed: () => Navigator.pop(context))),
                  const Center(
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      Text('Create Account', style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w800)),
                      SizedBox(height: 4),
                      Text('Join the community and get things back home', style: TextStyle(color: Colors.white70, fontSize: 12)),
                    ]),
                  ),
                ]),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: FadeIn(
                  child: Form(
                    key: _form,
                    child: Column(children: [
                      AppField(controller: _name, hint: 'Full Name', icon: Icons.person_outline,
                          validator: (v) => (v == null || v.trim().isEmpty) ? 'Enter your name' : null),
                      const SizedBox(height: 14),
                      AppField(controller: _email, hint: 'Email', icon: Icons.mail_outline, keyboard: TextInputType.emailAddress,
                          validator: (v) => (v == null || !v.contains('@')) ? 'Enter a valid email' : null),
                      const SizedBox(height: 14),
                      AppField(controller: _pass, hint: 'Password', icon: Icons.lock_outline, obscure: true,
                          validator: (v) => (v == null || v.length < 6) ? 'At least 6 characters' : null),
                      const SizedBox(height: 14),
                      AppField(controller: _confirm, hint: 'Confirm Password', icon: Icons.lock_outline, obscure: true,
                          validator: (v) => v != _pass.text ? 'Passwords do not match' : null),
                      const SizedBox(height: 14),
                      AppField(controller: _phone, hint: 'Phone number', icon: Icons.phone_outlined, keyboard: TextInputType.phone,
                          validator: (v) {
                            final t = (v ?? '').replaceAll(RegExp(r'[\s-]'), '');
                            if (t.isEmpty) return _social.text.trim().isEmpty ? 'Enter a phone number or a social link' : null;
                            return RegExp(r'^(\+20|0020|0)?1[0125][0-9]{8}$').hasMatch(t) ? null : 'Enter a valid Egyptian mobile number';
                          }),
                      const SizedBox(height: 14),
                      AppField(controller: _social, hint: 'Social media link (optional if phone given)', icon: Icons.link_rounded, keyboard: TextInputType.url,
                          validator: (v) {
                            final t = (v ?? '').trim();
                            if (t.isEmpty) return _phone.text.trim().isEmpty ? 'Enter a phone number or a social link' : null;
                            return ProfileService.normalizeLink(t) == null ? 'Enter a valid link' : null;
                          }),
                      const Padding(
                        padding: EdgeInsets.only(top: 8),
                        child: Text('Your name, email and phone/social link will be visible to people who contact you about a report.', style: TextStyle(color: AppColors.grey, fontSize: 11.5)),
                      ),
                      const SizedBox(height: 20),
                      GradientButton(
                          label: 'Sign Up', loading: _loading,
                          onTap: () {
                            if (_form.currentState!.validate()) {
                              _go(() => _auth.signUp(_name.text, _email.text, _pass.text,
                                  phone: _phone.text.replaceAll(RegExp(r'[\s-]'), ''), socialLink: ProfileService.normalizeLink(_social.text) ?? ''));
                            }
                          }),
                      const SizedBox(height: 14),
                      const Text('or', style: TextStyle(color: AppColors.grey)),
                      const SizedBox(height: 14),
                      GoogleButton(onTap: _loading ? null : () => _go(_auth.google)),
                      const SizedBox(height: 20),
                      Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                        const Text('Already have an account? '),
                        GestureDetector(onTap: () => Navigator.pop(context),
                            child: const Text('Login', style: TextStyle(color: AppColors.navy, fontWeight: FontWeight.w800))),
                      ]),
                    ]),
                  ),
                ),
              ),
            ),
          ]),
        ),
      );
}
