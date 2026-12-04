import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../data/constants.dart';
import '../models/report.dart';
import '../services/auth_service.dart';
import '../services/report_service.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/contact_dialog.dart';
import 'report_details_screen.dart';

/// شاشة 9: Item Details (بلاغ أي مستخدم) + المطابقات المحتملة + التواصل مع صاحب البلاغ
class ItemDetailsScreen extends StatelessWidget {
  final String id;
  const ItemDetailsScreen({super.key, required this.id});

  @override
  Widget build(BuildContext context) => StreamBuilder<Report>(
        stream: ReportService().report(id),
        builder: (context, snap) {
          if (!snap.hasData) return Scaffold(appBar: AppBar(), body: const Center(child: CircularProgressIndicator()));
          final r = snap.data!;
          final c = r.isLost ? AppColors.red : AppColors.green;
          final mine = r.userId == AuthService().currentUser?.uid;
          return Scaffold(
            body: ListView(padding: EdgeInsets.zero, children: [
              Stack(children: [
                SizedBox(height: 280, width: double.infinity, child: r.imageBytes != null
                    ? Image.memory(r.imageBytes!, fit: BoxFit.cover)
                    : Container(decoration: BoxDecoration(gradient: r.isLost ? AppColors.lostGradient : AppColors.foundGradient),
                        child: Icon(categoryIcon(r.category), size: 90, color: Colors.white.withValues(alpha: .8)))),
                SafeArea(child: Padding(padding: const EdgeInsets.all(8), child: CircleAvatar(backgroundColor: Colors.white, child: IconButton(icon: const Icon(Icons.arrow_back_ios_new, size: 18), onPressed: () => Navigator.pop(context))))),
              ]),
              Transform.translate(
                offset: const Offset(0, -24),
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: const BoxDecoration(color: AppColors.bg, borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Expanded(child: Text(r.itemName, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800))),
                      Pill(r.isLost ? 'Lost' : 'Found', c),
                    ]),
                    const SizedBox(height: 10),
                    _row(Icons.category_outlined, 'Category: ${r.category}'),
                    _row(Icons.place_outlined, r.place.isEmpty ? 'Location not set' : r.place),
                    _row(Icons.calendar_today_outlined, fmtDate(r.date)),
                    _row(Icons.flag_outlined, 'Status: ${r.statusLabel}'),
                    const SizedBox(height: 14),
                    AppCard(child: SizedBox(width: double.infinity, child: Text(r.description.isEmpty ? '-' : r.description, style: const TextStyle(height: 1.5)))),
                    const SizedBox(height: 22),
                    const Text('Potential Matches', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 10),
                    StreamBuilder<List<Report>>(
                      stream: ReportService().matchesFor(r),
                      builder: (context, ms) {
                        final l = ms.data ?? [];
                        if (l.isEmpty) return const Text('No matches yet', style: TextStyle(color: AppColors.grey));
                        return Column(children: [for (final m in l) ReportTile(m, onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ItemDetailsScreen(id: m.id))))]);
                      },
                    ),
                    const SizedBox(height: 14),
                    if (mine)
                      GradientButton(label: 'Manage my report', icon: Icons.tune_rounded, onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ReportDetailsScreen(id: r.id))))
                    else
                      GradientButton(label: 'Contact Reporter', icon: Icons.chat_bubble_outline_rounded, onTap: () => _contact(context, r)),
                  ]),
                ),
              ),
            ]),
          );
        },
      );

  Widget _row(IconData i, String t) => Padding(padding: const EdgeInsets.symmetric(vertical: 3), child: Row(children: [Icon(i, size: 17, color: AppColors.sky), const SizedBox(width: 8), Expanded(child: Text(t, style: const TextStyle(color: AppColors.grey)))]));

  void _contact(BuildContext context, Report r) =>
      showContactDialog(context, userId: r.userId, fallbackName: r.userName, fallbackEmail: r.userEmail);
}
