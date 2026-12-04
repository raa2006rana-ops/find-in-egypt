import 'package:flutter/material.dart';
import '../models/report.dart';
import '../services/report_service.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'item_details_screen.dart';

/// Potential Matches: لكل بلاغ ليكي، بنعرض البلاغات المحتملة المطابقة له
/// (النوع المعاكس + نفس القسم، مرتبة بالأقرب في المحافظة والاسم)
class PotentialMatchesScreen extends StatelessWidget {
  const PotentialMatchesScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Potential Matches')),
        body: StreamBuilder<List<Report>>(
          stream: ReportService().myReports(),
          builder: (context, snap) {
            if (!snap.hasData) return const Center(child: CircularProgressIndicator());
            final mine = snap.data!.where((r) => r.status < 3).toList();
            if (mine.isEmpty) return const EmptyState(Icons.compare_arrows_rounded, 'Create a lost or found report first\nand your matches will show up here');
            return ListView(padding: const EdgeInsets.all(18), children: [for (final r in mine) _Section(r)]);
          },
        ),
      );
}

class _Section extends StatelessWidget {
  final Report r;
  const _Section(this.r);
  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Pill(r.isLost ? 'Lost' : 'Found', r.isLost ? AppColors.red : AppColors.green),
          const SizedBox(width: 8),
          Expanded(child: Text('Matches for "${r.itemName}"', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15))),
        ]),
        const SizedBox(height: 10),
        StreamBuilder<List<Report>>(
          stream: ReportService().matchesFor(r),
          builder: (context, ms) {
            final l = ms.data ?? [];
            if (l.isEmpty) return const Padding(padding: EdgeInsets.only(bottom: 18), child: Text('No matches yet', style: TextStyle(color: AppColors.grey)));
            return Column(children: [
              for (final m in l) ReportTile(m, onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ItemDetailsScreen(id: m.id)))),
              const SizedBox(height: 8),
            ]);
          },
        ),
      ]);
}
