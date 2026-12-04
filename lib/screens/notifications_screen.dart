import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../services/report_service.dart';
import '../theme.dart';
import '../widgets/common.dart';

/// شاشة 16: Notifications (من Firestore: users/{uid}/notifications)
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});
  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  @override
  void initState() {
    super.initState();
    ReportService().markAllRead(); // فتح الشاشة = قرأتهم، فالنقطة الحمرا تختفي
  }


  (IconData, Color) _style(String t) {
    if (t.contains('Found')) return (Icons.celebration_rounded, AppColors.green);
    if (t.contains('Search')) return (Icons.travel_explore_rounded, AppColors.sky);
    if (t.contains('Reply')) return (Icons.reply_rounded, AppColors.sky);
    if (t.contains('Match')) return (Icons.compare_arrows_rounded, AppColors.green);
    if (t.contains('Recovered')) return (Icons.celebration_rounded, AppColors.gold);
    if (t.contains('Status')) return (Icons.update_rounded, AppColors.sky);
    return (Icons.description_rounded, AppColors.navy);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Notifications')),
        body: StreamBuilder<List<Map<String, dynamic>>>(
          stream: ReportService().notifications(),
          builder: (context, snap) {
            if (!snap.hasData) return const Center(child: CircularProgressIndicator());
            final l = snap.data!;
            if (l.isEmpty) return const EmptyState(Icons.notifications_none_rounded, 'No notifications yet');
            return ListView(padding: const EdgeInsets.all(18), children: [
              for (final n in l)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: AppCard(
                    child: Row(children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(color: _style(n['title'] ?? '').$2.withValues(alpha: .12), shape: BoxShape.circle),
                        child: Icon(_style(n['title'] ?? '').$1, color: _style(n['title'] ?? '').$2),
                      ),
                      const SizedBox(width: 12),
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(n['title'] ?? '', style: const TextStyle(fontWeight: FontWeight.w700)),
                        Text(n['body'] ?? '', style: const TextStyle(color: AppColors.grey, fontSize: 13)),
                      ])),
                      Text(n['createdAt'] is Timestamp ? timeAgo((n['createdAt'] as Timestamp).toDate()) : '', style: const TextStyle(color: AppColors.grey, fontSize: 11)),
                    ]),
                  ),
                ),
            ]);
          },
        ),
      );
}
