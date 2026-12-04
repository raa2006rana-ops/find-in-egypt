import 'package:flutter/material.dart';
import '../models/report.dart';
import '../services/report_service.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'report_details_screen.dart';

/// شاشة 10: My Reports (تبويبين Lost / Found)
class MyReportsScreen extends StatelessWidget {
  const MyReportsScreen({super.key});
  @override
  Widget build(BuildContext context) => StreamBuilder<List<Report>>(
        stream: ReportService().myReports(),
        builder: (context, snap) {
          final all = snap.data ?? [];
          final lost = all.where((r) => r.isLost).toList();
          final found = all.where((r) => !r.isLost).toList();
          return DefaultTabController(
            length: 2,
            child: Column(children: [
              const Padding(padding: EdgeInsets.fromLTRB(18, 18, 18, 8), child: Align(alignment: Alignment.centerLeft, child: Text('My Reports', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800)))),
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: softShadow(.05)),
                child: TabBar(
                  dividerColor: Colors.transparent,
                  indicatorSize: TabBarIndicatorSize.tab,
                  indicator: BoxDecoration(color: AppColors.navy, borderRadius: BorderRadius.circular(13)),
                  labelColor: Colors.white,
                  unselectedLabelColor: AppColors.grey,
                  tabs: [Tab(text: 'Lost (${lost.length})'), Tab(text: 'Found (${found.length})')],
                ),
              ),
              Expanded(
                child: !snap.hasData
                    ? const Center(child: CircularProgressIndicator())
                    : TabBarView(children: [_list(context, lost), _list(context, found)]),
              ),
            ]),
          );
        },
      );

  Widget _list(BuildContext context, List<Report> l) => l.isEmpty
      ? const EmptyState(Icons.description_outlined, 'No reports here yet')
      : ListView(padding: const EdgeInsets.all(18), children: [
          for (final r in l) ReportTile(r, showStatus: true, onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ReportDetailsScreen(id: r.id)))),
        ]);
}
