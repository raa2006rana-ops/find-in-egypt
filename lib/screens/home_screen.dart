import 'package:flutter/material.dart';
import '../models/report.dart';
import '../services/auth_service.dart';
import '../services/report_service.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'amanat_screen.dart';
import 'help_screen.dart';
import 'item_details_screen.dart';
import 'notifications_screen.dart';
import 'potential_matches_screen.dart';
import 'report_form_screen.dart';
import 'search_screen.dart';

/// شاشة 4: Home
class HomeScreen extends StatelessWidget {
  final void Function(int) goTab;
  const HomeScreen({super.key, required this.goTab});

  void _push(BuildContext c, Widget w) => Navigator.push(c, MaterialPageRoute(builder: (_) => w));

  @override
  Widget build(BuildContext context) {
    final name = (AuthService().currentUser?.displayName ?? '').split(' ').first;
    return ListView(padding: EdgeInsets.zero, children: [
      GradientHeader(
        height: 190,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Hello, ${name.isEmpty ? 'there' : name} 👋', style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w800)),
                  const Text('Find what you lost or help others', style: TextStyle(color: Colors.white70)),
                ]),
              ),
              Container(
                decoration: BoxDecoration(color: Colors.white.withValues(alpha: .18), shape: BoxShape.circle),
                child: StreamBuilder<int>(
                  stream: ReportService().unreadCount(),
                  builder: (context, snap) {
                    final n = snap.data ?? 0;
                    return Stack(clipBehavior: Clip.none, children: [
                      IconButton(color: Colors.white, icon: const Icon(Icons.notifications_none_rounded), onPressed: () => _push(context, const NotificationsScreen())),
                      if (n > 0)
                        Positioned(
                          right: 6, top: 6,
                          child: Container(
                            width: 12, height: 12,
                            decoration: BoxDecoration(color: AppColors.red, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 1.5)),
                          ),
                        ),
                    ]);
                  },
                ),
              ),
            ]),
            const SizedBox(height: 18),
            GestureDetector(
              onTap: () => goTab(1),
              child: Container(
                height: 50,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: softShadow(.2)),
                child: const Row(children: [
                  Icon(Icons.search, color: AppColors.sky),
                  SizedBox(width: 10),
                  Expanded(child: Text('Search for items, categories, or locations...', overflow: TextOverflow.ellipsis, style: TextStyle(color: AppColors.grey, fontSize: 13))),
                ]),
              ),
            ),
          ]),
        ),
      ),
      Padding(
        padding: const EdgeInsets.all(18),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          FadeIn(
            child: Row(children: [
              Expanded(child: _BigCard('Report Lost Item', 'I lost something', Icons.search_off_rounded, AppColors.lostGradient,
                  () => _push(context, const ReportFormScreen(lost: true)))),
              const SizedBox(width: 14),
              Expanded(child: _BigCard('Report Found Item', 'I found something', Icons.check_circle_outline_rounded, AppColors.foundGradient,
                  () => _push(context, const ReportFormScreen(lost: false)))),
            ]),
          ),
          const SizedBox(height: 18),
          FadeIn(
            delayMs: 150,
            child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              _Quick(Icons.compare_arrows_rounded, 'Potential\nMatches', () => _push(context, const PotentialMatchesScreen())),
              _Quick(Icons.support_agent_rounded, 'Help Me Find\nIt', () => _push(context, const HelpScreen())),
              _Quick(Icons.account_balance_rounded, 'Amanat\nCenters', () => _push(context, const AmanatScreen())),
            ]),
          ),
          const SizedBox(height: 24),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            const Text('Recent Reports', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            GestureDetector(onTap: () => _push(context, const SearchResultsScreen(title: 'All Reports')),
                child: const Text('View All', style: TextStyle(color: AppColors.navy, fontWeight: FontWeight.w600))),
          ]),
          const SizedBox(height: 12),
          StreamBuilder<List<Report>>(
            stream: ReportService().allReports(limit: 5),
            builder: (context, snap) {
              if (snap.hasError) return const EmptyState(Icons.cloud_off, 'Could not load reports');
              if (!snap.hasData) return const Padding(padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator()));
              if (snap.data!.isEmpty) return const EmptyState(Icons.inbox_outlined, 'No reports yet.\nBe the first to report!');
              return Column(children: [for (final r in snap.data!) ReportTile(r, onTap: () => _push(context, ItemDetailsScreen(id: r.id)))]);
            },
          ),
        ]),
      ),
    ]);
  }
}

class _BigCard extends StatelessWidget {
  final String title, sub;
  final IconData icon;
  final Gradient g;
  final VoidCallback onTap;
  const _BigCard(this.title, this.sub, this.icon, this.g, this.onTap);
  @override
  Widget build(BuildContext context) => Container(
        height: 128,
        decoration: BoxDecoration(gradient: g, borderRadius: BorderRadius.circular(22), boxShadow: softShadow(.2)),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(22),
            onTap: onTap,
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: Colors.white.withValues(alpha: .22), shape: BoxShape.circle), child: Icon(icon, color: Colors.white, size: 26)),
              const SizedBox(height: 10),
              Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
              Text(sub, style: const TextStyle(color: Colors.white70, fontSize: 12)),
            ]),
          ),
        ),
      );
}

class _Quick extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _Quick(this.icon, this.label, this.onTap);
  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: SizedBox(
          width: 96,
          child: Column(children: [
            Container(
              width: 62, height: 62,
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: softShadow(.08)),
              child: Icon(icon, color: AppColors.navy, size: 28),
            ),
            const SizedBox(height: 8),
            Text(label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
          ]),
        ),
      );
}
