import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../services/profile_service.dart';
import '../widgets/user_avatar.dart';
import 'account_screen.dart';
import 'amanat_screen.dart';
import 'help_screen.dart';
import 'notifications_screen.dart';
import 'settings_screen.dart';

/// شاشة 12: Profile
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});
  @override
  Widget build(BuildContext context) {
    void go(Widget w) => Navigator.push(context, MaterialPageRoute(builder: (_) => w));
    return ListView(padding: EdgeInsets.zero, children: [
      StreamBuilder<UserProfile>(
        stream: ProfileService().profile(),
        builder: (context, snap) {
          final p = snap.data ?? UserProfile(name: AuthService().currentUser?.displayName ?? '', email: AuthService().currentUser?.email ?? '');
          return GradientHeader(
            height: 230,
            child: Center(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                UserAvatar(p, radius: 40),
                const SizedBox(height: 10),
                Text(p.name.isEmpty ? 'User' : p.name, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800)),
                Text(p.email, style: const TextStyle(color: Colors.white70)),
                if (p.governorate.isNotEmpty || p.phone.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text([if (p.governorate.isNotEmpty) p.governorate, if (p.phone.isNotEmpty) p.phone].join('  •  '), style: const TextStyle(color: Colors.white70, fontSize: 12)),
                  ),
              ]),
            ),
          );
        },
      ),
      Padding(
        padding: const EdgeInsets.all(18),
        child: Column(children: [
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(children: [
              _item(Icons.person_outline, 'Account Information', () => go(const AccountScreen())),
              _item(Icons.support_agent_rounded, 'Help Me Find It', () => go(const HelpScreen())),
              _item(Icons.account_balance_rounded, 'Amanat Centers', () => go(const AmanatScreen())),
              _item(Icons.settings_outlined, 'Settings', () => go(const SettingsScreen())),
              _item(Icons.notifications_none_rounded, 'Notifications', () => go(const NotificationsScreen()), last: true),
            ]),
          ),
          const SizedBox(height: 20),
          OutlinedButton.icon(
            onPressed: () => AuthService().logout(),
            icon: const Icon(Icons.logout_rounded),
            label: const Text('Log Out'),
            style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.red, minimumSize: const Size.fromHeight(52),
                side: const BorderSide(color: AppColors.red), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
          ),
        ]),
      ),
    ]);
  }

  Widget _item(IconData i, String t, VoidCallback f, {bool last = false}) => Column(children: [
        ListTile(
          leading: Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: AppColors.navy.withValues(alpha: .08), borderRadius: BorderRadius.circular(12)), child: Icon(i, color: AppColors.navy, size: 20)),
          title: Text(t, style: const TextStyle(fontWeight: FontWeight.w600)),
          trailing: const Icon(Icons.chevron_right, color: AppColors.grey),
          onTap: f,
        ),
        if (!last) const Divider(height: 1, indent: 70),
      ]);
}
