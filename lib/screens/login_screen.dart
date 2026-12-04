import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'signup_screen.dart';

/// شاشة 2: Login
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _pass = TextEditingController();
  final _auth = AuthService();
  bool _loading = false;

  @override
  void dispose() {
    _email.dispose();
    _pass.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() action) async {
    setState(() => _loading = true);
    try {
      await action(); // لو نجح، AuthGate هينقلنا للـ Home لوحده
    } catch (e) {
      if (mounted) showMsg(context, AuthService.message(e));
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _forgot() async {
    if (_email.text.trim().isEmpty) {
      showMsg(context, 'Please enter your email first');
      return;
    }
    await _run(() async {
      await _auth.resetPassword(_email.text);
      if (mounted) showMsg(context, 'We sent a password reset link to your email');
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SingleChildScrollView(
          child: Column(children: [
            GradientHeader(
              height: 260,
              child: SafeArea(
                child: Center(
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Container(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 6),
                      decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle, boxShadow: softShadow(.3)),
                      child: const AppLogo(size: 38),
                    ),
                    const SizedBox(height: 12),
                    const AppTitle(size: 28, light: true),
                    const Text('Find It. Report It. Return It.', style: TextStyle(color: Colors.white70, fontSize: 12)),
                  ]),
                ),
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
                      const Text('Welcome back!', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 4),
                      const Text('Log in to your account', style: TextStyle(color: AppColors.grey)),
                      const SizedBox(height: 24),
                      AppField(controller: _email, hint: 'Email', icon: Icons.mail_outline, keyboard: TextInputType.emailAddress,
                          validator: (v) => (v == null || !v.contains('@')) ? 'Enter a valid email' : null),
                      const SizedBox(height: 14),
                      AppField(controller: _pass, hint: 'Password', icon: Icons.lock_outline, obscure: true,
                          validator: (v) => (v == null || v.length < 6) ? 'At least 6 characters' : null),
                      Align(alignment: Alignment.centerRight, child: TextButton(onPressed: _forgot, child: const Text('Forgot password?'))),
                      GradientButton(
                          label: 'Login', loading: _loading,
                          onTap: () { if (_form.currentState!.validate()) _run(() => _auth.login(_email.text, _pass.text)); }),
                      const SizedBox(height: 14),
                      const Text('or', style: TextStyle(color: AppColors.grey)),
                      const SizedBox(height: 14),
                      GoogleButton(onTap: _loading ? null : () => _run(_auth.google)),
                      const SizedBox(height: 20),
                      Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                        const Text("Don't have an account? "),
                        GestureDetector(
                          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SignUpScreen())),
                          child: const Text('Sign Up', style: TextStyle(color: AppColors.navy, fontWeight: FontWeight.w800)),
                        ),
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
