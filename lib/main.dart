import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'firebase_options.dart';
import 'screens/login_screen.dart';
import 'screens/main_shell.dart';
import 'screens/splash_screen.dart';
import 'services/auth_service.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // تشغيل Firebase قبل ما التطبيق يبدأ
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const FindInEgyptApp());
}

class FindInEgyptApp extends StatelessWidget {
  const FindInEgyptApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Find In Egypt',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        home: const AuthGate(),
      );
}

/// "البوّاب": بيعرض Splash ثانيتين، وبعدها يبص على حالة تسجيل الدخول:
/// مسجل دخول -> الشاشة الرئيسية، مش مسجل -> Login.
class AuthGate extends StatefulWidget {
  const AuthGate({super.key});
  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  bool _splashDone = false;

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) setState(() => _splashDone = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_splashDone) return const SplashScreen();
    return StreamBuilder<User?>(
      stream: AuthService().userChanges,
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) return const SplashScreen();
        return snap.hasData ? const MainShell() : const LoginScreen();
      },
    );
  }
}
