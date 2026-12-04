import 'package:flutter/material.dart';
import '../services/profile_service.dart';
import 'account_screen.dart';
import 'home_screen.dart';
import 'my_reports_screen.dart';
import 'profile_screen.dart';
import 'search_screen.dart';

/// الإطار الرئيسي: الشاشة + شريط التنقل تحت (Home / Search / My Reports / Profile)
class MainShell extends StatefulWidget {
  const MainShell({super.key});
  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _i = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkProfile());
  }

  /// أي مستخدم (قديم أو دخل بجوجل) بدون بيانات تواصل: نفتحله شاشة إكمال البروفايل الإجبارية
  Future<void> _checkProfile() async {
    var p = await ProfileService().current();
    if (!p.isComplete) {
      await Future.delayed(const Duration(milliseconds: 1500)); // نديله فرصة لو لسه بيتسجل
      p = await ProfileService().current();
    }
    if (!p.isComplete && mounted) {
      await Navigator.push(context, MaterialPageRoute(builder: (_) => const AccountScreen(required: true)));
    }
  }
  void goTab(int i) => setState(() => _i = i);

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      HomeScreen(goTab: goTab),
      const SearchScreen(),
      const MyReportsScreen(),
      const ProfileScreen(),
    ];
    return Scaffold(
      body: SafeArea(bottom: false, child: AnimatedSwitcher(duration: const Duration(milliseconds: 250), child: KeyedSubtree(key: ValueKey(_i), child: pages[_i]))),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _i,
        onDestinationSelected: goTab,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home_rounded), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.search), selectedIcon: Icon(Icons.search_rounded), label: 'Search'),
          NavigationDestination(icon: Icon(Icons.description_outlined), selectedIcon: Icon(Icons.description), label: 'My Reports'),
          NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }
}
