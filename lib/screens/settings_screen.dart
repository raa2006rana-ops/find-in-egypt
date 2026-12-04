import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'account_screen.dart';

/// شاشة 17: Settings
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notif = true;
  final _auth = AuthService();

  Future<void> _changePassword() async {
    final email = _auth.currentUser?.email;
    if (email == null) return;
    await _auth.resetPassword(email);
    if (mounted) showMsg(context, 'We sent a password reset link to $email');
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Settings')),
        body: ListView(padding: const EdgeInsets.all(18), children: [
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(children: [
              _t(Icons.person_outline, 'Account Information', onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AccountScreen()))),
              _t(Icons.lock_outline, 'Change Password', onTap: _changePassword),
              ListTile(
                leading: _ic(Icons.notifications_none_rounded),
                title: const Text('Notifications', style: TextStyle(fontWeight: FontWeight.w600)),
                trailing: Switch(value: _notif, activeThumbColor: AppColors.green, onChanged: (v) => setState(() => _notif = v)),
              ),
              _t(Icons.language, 'Language', trailing: const Text('English', style: TextStyle(color: AppColors.grey)), onTap: () => showMsg(context, 'Arabic is coming soon')),
              _t(Icons.help_outline, 'Help & Support', onTap: () => showMsg(context, 'Support: coming soon')),
              _t(Icons.info_outline, 'About App', onTap: () => showAboutDialog(context: context, applicationName: 'Find In Egypt', applicationVersion: '1.0.0', children: const [Text('Smart Lost & Found app. Flutter + Firebase.')])),
            ]),
          ),
        ]),
      );

  Widget _ic(IconData i) => Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: AppColors.navy.withValues(alpha: .08), borderRadius: BorderRadius.circular(12)), child: Icon(i, color: AppColors.navy, size: 20));

  Widget _t(IconData i, String t, {Widget? trailing, required VoidCallback onTap}) => ListTile(
        leading: _ic(i), title: Text(t, style: const TextStyle(fontWeight: FontWeight.w600)),
        trailing: trailing ?? const Icon(Icons.chevron_right, color: AppColors.grey), onTap: onTap);
}
