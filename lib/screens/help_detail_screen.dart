import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../services/search_service.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/contact_dialog.dart';
import 'help_screen.dart';

/// تفاصيل طلب البحث: للمستخدم (يوافق على السعر/يلغي) وللفريق (يقبل ويحدد السعر / يحدّث الحالة)
class HelpDetailScreen extends StatelessWidget {
  final String requestId;
  const HelpDetailScreen({super.key, required this.requestId});

  Future<void> _accept(BuildContext context, SearchRequest r) async {
    final t = await SearchService().myTeam().first;
    if (t == null || !t.approved || !context.mounted) return;
    final c = TextEditingController(text: t.feeNote);
    final fee = await showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Accept and offer a fee'),
        content: TextField(controller: c, decoration: const InputDecoration(labelText: 'Fee offer (free text)', hintText: 'e.g. 300 EGP')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(onPressed: () => Navigator.pop(context, c.text.trim()), child: const Text('Send offer')),
        ],
      ),
    );
    if (fee == null || fee.isEmpty) return;
    final ok = await SearchService().accept(r, t, fee);
    if (context.mounted) showMsg(context, ok ? 'Offer sent to the owner' : 'Another team already took this request');
  }

  @override
  Widget build(BuildContext context) {
    final me = FirebaseAuth.instance.currentUser!.uid;
    return Scaffold(
      appBar: AppBar(title: const Text('Search Request')),
      body: StreamBuilder<SearchRequest?>(
        stream: SearchService().request(requestId),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
          if (!snap.hasData) return const EmptyState(Icons.check_circle_outline_rounded, 'This request is closed and was removed');
          final r = snap.data!;
          final isOwner = r.userId == me;
          final isTeam = r.teamId == me;
          final svc = SearchService();
          Widget btn(String t, IconData i, VoidCallback f, {Color? c}) => SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                    style: c == null ? null : ElevatedButton.styleFrom(backgroundColor: c, foregroundColor: Colors.white),
                    onPressed: f, icon: Icon(i), label: Text(t)),
              );
          Widget row(String k, String v) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  SizedBox(width: 90, child: Text(k, style: const TextStyle(color: AppColors.grey))),
                  Expanded(child: Text(v.isEmpty ? '-' : v, style: const TextStyle(fontWeight: FontWeight.w600))),
                ]),
              );
          final actions = <Widget>[];
          if (isOwner) {
            if (r.status == 'offered') {
              actions.add(btn('Agree on the fee', Icons.check_circle_rounded, () => svc.agreeFee(r), c: AppColors.green));
              actions.add(btn('Decline offer', Icons.close_rounded, () => svc.declineOffer(r), c: AppColors.red));
            }
            if (r.status == 'open' || r.status == 'offered') actions.add(btn('Cancel request', Icons.cancel_outlined, () async { await svc.cancel(r); if (context.mounted) Navigator.pop(context); }, c: AppColors.grey));
            if (r.status == 'not_found') actions.add(btn('Delete request', Icons.delete_outline_rounded, () async { await svc.remove(r); if (context.mounted) Navigator.pop(context); }, c: AppColors.grey));
            if (r.teamId.isNotEmpty) actions.add(btn('Contact team', Icons.call_rounded, () => showContactDialog(context, userId: r.teamId, fallbackName: r.teamName)));
          } else if (isTeam) {
            if (r.status == 'searching') {
              actions.add(btn('Mark as found', Icons.celebration_rounded, () async { await svc.finish(r, true); if (context.mounted) { Navigator.pop(context); showMsg(context, 'Marked as found. The request was removed.'); } }, c: AppColors.green));
              actions.add(btn('Could not find it', Icons.search_off_rounded, () => svc.finish(r, false), c: AppColors.red));
            }
            actions.add(btn('Contact owner', Icons.call_rounded, () => showContactDialog(context, userId: r.userId, fallbackName: r.userName)));
          } else if (r.status == 'open') {
            actions.add(btn('Accept and offer a fee', Icons.handshake_rounded, () => _accept(context, r), c: AppColors.navy));
          }
          return ListView(padding: const EdgeInsets.all(18), children: [
            AppCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(child: Text(r.item, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800))),
                statusChip(r.status),
              ]),
              const SizedBox(height: 12),
              row('Description', r.details),
              row('Governorate', r.governorate),
              row('Place / time', r.place),
              row('Requested by', r.userName),
              row('Posted', timeAgo(r.createdAt)),
              if (r.teamName.isNotEmpty) row('Team', r.teamName),
              if (r.fee.isNotEmpty) row('Fee offer', r.fee),
            ])),
            const SizedBox(height: 14),
            if (r.status == 'offered' || r.status == 'searching')
              const Padding(
                padding: EdgeInsets.only(bottom: 14),
                child: Text('The fee is agreed directly between you and the team. Payment is made outside the app. Never pay before the team shows you the item.',
                    style: TextStyle(color: AppColors.grey, fontSize: 12)),
              ),
            for (final a in actions) Padding(padding: const EdgeInsets.only(bottom: 10), child: a),
          ]);
        },
      ),
    );
  }
}
