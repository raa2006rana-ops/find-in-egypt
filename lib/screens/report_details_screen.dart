import 'package:flutter/material.dart';
import '../models/report.dart';
import '../services/report_service.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'report_form_screen.dart';

/// شاشة 11: Report Details + Status Tracking (Timeline). صاحب البلاغ يقدر يحدّث الحالة.
class ReportDetailsScreen extends StatelessWidget {
  final String id;
  const ReportDetailsScreen({super.key, required this.id});

  @override
  Widget build(BuildContext context) => StreamBuilder<Report>(
        stream: ReportService().report(id),
        builder: (context, snap) {
          if (!snap.hasData) return Scaffold(appBar: AppBar(), body: const Center(child: CircularProgressIndicator()));
          final r = snap.data!;
          final c = r.isLost ? AppColors.red : AppColors.green;
          return Scaffold(
            appBar: AppBar(title: const Text('Report Details'), actions: [
              IconButton(
                  tooltip: 'Edit report',
                  icon: const Icon(Icons.edit_outlined, color: AppColors.navy),
                  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ReportFormScreen(lost: r.isLost, existing: r)))),
              IconButton(icon: const Icon(Icons.delete_outline, color: AppColors.red), onPressed: () => _confirmDelete(context, r)),
            ]),
            body: ListView(padding: const EdgeInsets.all(18), children: [
              Center(child: ReportImage(r, size: 190, radius: 26)),
              const SizedBox(height: 16),
              Row(children: [
                Expanded(child: Text(r.itemName, style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w800))),
                Pill(r.isLost ? 'Lost' : 'Found', c),
              ]),
              const SizedBox(height: 8),
              Text('${r.category}  •  ${r.place}  •  ${fmtDate(r.date)}', style: const TextStyle(color: AppColors.grey, fontSize: 13)),
              const SizedBox(height: 8),
              Text(r.description, style: const TextStyle(height: 1.5)),
              const SizedBox(height: 22),
              const Text('Status Tracking', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
              const SizedBox(height: 12),
              AppCard(
                child: Column(children: [
                  for (var i = 0; i < statusSteps.length; i++) _step(i, r.status, i == statusSteps.length - 1),
                ]),
              ),
              const SizedBox(height: 18),
              OutlinedButton.icon(
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ReportFormScreen(lost: r.isLost, existing: r))),
                icon: const Icon(Icons.edit_outlined),
                label: const Text('Edit Report (details & photo)'),
                style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
              ),
              const SizedBox(height: 12),
              if (r.status < 3) ...[
                GradientButton(
                  label: r.isLost ? 'I found it - Mark as Resolved' : 'Item returned - Mark as Resolved',
                  icon: Icons.check_circle_outline_rounded,
                  gradient: AppColors.foundGradient,
                  onTap: () => _resolve(context, r),
                ),
                const SizedBox(height: 12),
              ] else
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(color: AppColors.green.withValues(alpha: .12), borderRadius: BorderRadius.circular(16)),
                  child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Icon(Icons.verified_rounded, color: AppColors.green),
                    SizedBox(width: 8),
                    Text('Recovered - this report is resolved', style: TextStyle(color: AppColors.greenDark, fontWeight: FontWeight.w700)),
                  ]),
                ),
              if (r.status < 3)
                GradientButton(
                  label: 'Move to: ${statusSteps[r.status + 1]}',
                  icon: Icons.arrow_forward_rounded,
                  onTap: () async {
                    await ReportService().setStatus(r.id, r.status + 1);
                    await ReportService().notify('Report Status Updated', 'Your report "${r.itemName}" is now: ${statusSteps[r.status + 1]}.', r.id);
                    if (r.status + 1 == 3) await ReportService().notify('Item Recovered', 'Great news! "${r.itemName}" was recovered 🎉', r.id);
                  },
                ),
            ]),
          );
        },
      );

  /// "لقيته / تم التسليم": الحالة بتروح Recovered على طول، وبيختفي من المطابقات
  void _resolve(BuildContext context, Report r) => showDialog(
        context: context,
        builder: (_) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
          title: const Text('Mark as Resolved?'),
          content: const Text('The report will be marked as Recovered and removed from matches.'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
            TextButton(
                onPressed: () async {
                  final svc = ReportService();
                  Navigator.pop(context);
                  await svc.setStatus(r.id, 3);
                  await svc.notify('Item Recovered', 'Great news! "${r.itemName}" was recovered 🎉', r.id);
                },
                child: const Text('Yes, resolved')),
          ],
        ),
      );

  Widget _step(int i, int current, bool last) {
    final done = i <= current;
    return IntrinsicHeight(
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Column(children: [
          Container(
            width: 26, height: 26,
            decoration: BoxDecoration(shape: BoxShape.circle, color: done ? AppColors.green : AppColors.line),
            child: Icon(done ? Icons.check : Icons.circle, size: done ? 16 : 8, color: Colors.white),
          ),
          if (!last) Expanded(child: Container(width: 3, color: i < current ? AppColors.green : AppColors.line)),
        ]),
        const SizedBox(width: 14),
        Padding(
          padding: const EdgeInsets.only(bottom: 22),
          child: Text(statusSteps[i], style: TextStyle(fontWeight: done ? FontWeight.w700 : FontWeight.w400, color: done ? AppColors.text : AppColors.grey)),
        ),
      ]),
    );
  }

  void _confirmDelete(BuildContext context, Report r) => showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text('Delete report?'),
          content: const Text('This cannot be undone.'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
            TextButton(
                onPressed: () async {
                  await ReportService().delete(r.id);
                  if (context.mounted) { Navigator.pop(context); Navigator.pop(context); }
                },
                child: const Text('Delete', style: TextStyle(color: AppColors.red))),
          ],
        ),
      );
}
