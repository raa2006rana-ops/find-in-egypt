import 'package:flutter/material.dart';
import '../data/constants.dart';
import '../services/profile_gate.dart';
import '../services/search_service.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'help_detail_screen.dart';

/// شاشة 13: Help Me Find It - اطلب فريق بحث ينزل يدور على حاجتك في مكان الضياع (مقابل مبلغ بتتفقوا عليه برا التطبيق)
class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});
  @override
  Widget build(BuildContext context) => DefaultTabController(
        length: 3,
        child: Scaffold(
          appBar: AppBar(
            title: const Text('Help Me Find It'),
            bottom: const TabBar(tabs: [Tab(text: 'Request'), Tab(text: 'My Requests'), Tab(text: 'Team')]),
          ),
          body: const TabBarView(children: [_RequestTab(), _MyRequestsTab(), _TeamTab()]),
        ),
      );
}

Color statusColor(String s) {
  switch (s) {
    case 'found': return AppColors.green;
    case 'searching': return AppColors.sky;
    case 'offered': return AppColors.gold;
    case 'not_found':
    case 'cancelled': return AppColors.red;
    default: return AppColors.grey;
  }
}

Widget statusChip(String s) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: statusColor(s).withValues(alpha: .14), borderRadius: BorderRadius.circular(20)),
      child: Text(statusLabel(s), style: TextStyle(color: statusColor(s), fontSize: 11, fontWeight: FontWeight.w700)),
    );

Widget requestCard(BuildContext context, SearchRequest r, {bool showOwner = false}) => Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: AppCard(
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => HelpDetailScreen(requestId: r.id))),
        child: Row(children: [
          const CircleAvatar(backgroundColor: AppColors.field, child: Icon(Icons.travel_explore_rounded, color: AppColors.navy)),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(r.item, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 2),
            Text('${r.governorate}${r.place.isEmpty ? '' : ' • ${r.place}'}', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: AppColors.grey, fontSize: 12)),
            if (showOwner) Text('By ${r.userName.isEmpty ? 'User' : r.userName}', style: const TextStyle(color: AppColors.grey, fontSize: 12)),
            const SizedBox(height: 6),
            Row(children: [statusChip(r.status), const Spacer(), Text(timeAgo(r.createdAt), style: const TextStyle(color: AppColors.grey, fontSize: 11))]),
          ])),
        ]),
      ),
    );

// ---------------- تاب 1: اطلب فريق بحث ----------------
class _RequestTab extends StatefulWidget {
  const _RequestTab();
  @override
  State<_RequestTab> createState() => _RequestTabState();
}

class _RequestTabState extends State<_RequestTab> {
  final _item = TextEditingController(), _details = TextEditingController(), _place = TextEditingController();
  String _gov = 'Cairo';
  bool _sending = false;

  Future<void> _send() async {
    if (_item.text.trim().isEmpty || _place.text.trim().isEmpty) {
      showMsg(context, 'Please enter the item and the place where it was lost');
      return;
    }
    if (!await ensureProfileComplete(context)) return;
    setState(() => _sending = true);
    try {
      final n = await SearchService().create(item: _item.text.trim(), details: _details.text.trim(), governorate: _gov, place: _place.text.trim());
      if (n == 0) {
        if (mounted) {
          await showDialog(
            context: context,
            builder: (_) => AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
              title: const Text('No team available'),
              content: Text('No search team covers $_gov yet. Your request was not sent. Please try another governorate or check again later.'),
              actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('OK'))],
            ),
          );
        }
        if (mounted) setState(() => _sending = false);
        return;
      }
      _item.clear(); _details.clear(); _place.clear();
      if (mounted) {
        showMsg(context, 'Request sent to $n team(s) in $_gov');
        DefaultTabController.of(context).animateTo(1);
      }
    } catch (e) {
      if (mounted) showMsg(context, 'Could not send the request: $e');
    }
    if (mounted) setState(() => _sending = false);
  }

  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(18), children: [
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(gradient: AppColors.mainGradient, borderRadius: BorderRadius.circular(24), boxShadow: softShadow(.2)),
          child: const Column(children: [
            Icon(Icons.travel_explore_rounded, color: Colors.white, size: 48),
            SizedBox(height: 8),
            Text('Send a search team to the area\nwhere you lost your item.', textAlign: TextAlign.center, style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
            SizedBox(height: 4),
            Text('The fee is agreed directly with the team.', textAlign: TextAlign.center, style: TextStyle(color: Colors.white70, fontSize: 12)),
          ]),
        ),
        const SizedBox(height: 18),
        AppCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Item details', style: TextStyle(fontWeight: FontWeight.w800)),
          const SizedBox(height: 10),
          TextField(controller: _item, decoration: const InputDecoration(labelText: 'What did you lose?', hintText: 'e.g. Black leather wallet')),
          const SizedBox(height: 10),
          TextField(controller: _details, maxLines: 3, decoration: const InputDecoration(labelText: 'Description (color, brand, marks)')),
          const SizedBox(height: 14),
          const Text('Where was it lost?', style: TextStyle(fontWeight: FontWeight.w800)),
          const SizedBox(height: 10),
          DropdownButtonFormField<String>(
            initialValue: _gov,
            decoration: const InputDecoration(labelText: 'Governorate'),
            items: [for (final g in popularGovernorates) DropdownMenuItem(value: g, child: Text(g))],
            onChanged: (v) => setState(() => _gov = v ?? _gov),
          ),
          FutureBuilder<int>(
            key: ValueKey(_gov),
            future: SearchService().teamCount(_gov),
            builder: (context, s) {
              if (!s.hasData) return const SizedBox(height: 22);
              final n = s.data!;
              return Padding(
                padding: const EdgeInsets.only(top: 6, left: 4),
                child: Row(children: [
                  Icon(n > 0 ? Icons.check_circle_rounded : Icons.info_rounded, size: 16, color: n > 0 ? AppColors.green : AppColors.red),
                  const SizedBox(width: 6),
                  Expanded(child: Text(n > 0 ? '$n team(s) available in $_gov' : 'No team covers $_gov yet', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: n > 0 ? AppColors.green : AppColors.red))),
                ]),
              );
            },
          ),
          const SizedBox(height: 10),
          TextField(controller: _place, decoration: const InputDecoration(labelText: 'Area / exact place and time', hintText: 'e.g. Tahrir Square metro station, yesterday 6 PM')),
          const SizedBox(height: 14),
          const Text('A team that covers your governorate will accept the request and offer a fee. You decide whether to agree. Payment is arranged directly between you and the team, outside the app.',
              style: TextStyle(color: AppColors.grey, fontSize: 12)),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.gold, foregroundColor: AppColors.navyDark),
              onPressed: _sending ? null : _send,
              icon: const Icon(Icons.send_rounded),
              label: const Text('Request search team'),
            ),
          ),
        ])),
      ]);
}

// ---------------- تاب 2: طلباتي ----------------
class _MyRequestsTab extends StatelessWidget {
  const _MyRequestsTab();
  @override
  Widget build(BuildContext context) => StreamBuilder<List<SearchRequest>>(
        stream: SearchService().myRequests(),
        builder: (context, snap) {
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          final l = snap.data!;
          if (l.isEmpty) return const EmptyState(Icons.travel_explore_rounded, 'No search requests yet');
          return ListView(padding: const EdgeInsets.all(18), children: [for (final r in l) requestCard(context, r)]);
        },
      );
}

// ---------------- تاب 3: الفريق ----------------
void _editTeam(BuildContext context, Team t) => Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => Scaffold(appBar: AppBar(title: const Text('Edit team')), body: _TeamForm(team: t))),
  );

class _TeamTab extends StatelessWidget {
  const _TeamTab();
  @override
  Widget build(BuildContext context) => StreamBuilder<Team?>(
        stream: SearchService().myTeam(),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
          final t = snap.data;
          if (t == null) return const _TeamForm();
          if (!t.approved) {
            return ListView(padding: const EdgeInsets.all(18), children: [
              AppCard(child: Column(children: [
                const Icon(Icons.hourglass_top_rounded, color: AppColors.gold, size: 42),
                const SizedBox(height: 8),
                Text(t.name, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                const SizedBox(height: 6),
                const Text('Your team is waiting for approval by the app admin.', textAlign: TextAlign.center, style: TextStyle(color: AppColors.grey)),
                TextButton.icon(onPressed: () => _editTeam(context, t), icon: const Icon(Icons.edit_rounded, size: 18), label: const Text('Edit team')),
              ])),
            ]);
          }
          return StreamBuilder<List<SearchRequest>>(
            stream: SearchService().inbox(t),
            builder: (context, s2) {
              final l = s2.data ?? [];
              final mine = l.where((r) => r.teamId == t.id).toList();
              final open = l.where((r) => r.status == 'open' && r.userId != t.id).toList();
              return ListView(padding: const EdgeInsets.all(18), children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(gradient: AppColors.foundGradient, borderRadius: BorderRadius.circular(20), boxShadow: softShadow(.15)),
                  child: Row(children: [
                    const Icon(Icons.groups_rounded, color: Colors.white, size: 36),
                    const SizedBox(width: 12),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(t.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 16)),
                      Text('Covers: ${t.governorates.join(', ')}', style: const TextStyle(color: Colors.white70, fontSize: 12)),
                    ])),
                    IconButton(onPressed: () => _editTeam(context, t), icon: const Icon(Icons.edit_rounded, color: Colors.white), tooltip: 'Edit team'),
                  ]),
                ),
                const SizedBox(height: 18),
                const Text('New requests in your areas', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                const SizedBox(height: 10),
                if (open.isEmpty) const EmptyState(Icons.inbox_outlined, 'No new requests'),
                for (final r in open) requestCard(context, r, showOwner: true),
                const SizedBox(height: 14),
                const Text('My jobs', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                const SizedBox(height: 10),
                if (mine.isEmpty) const EmptyState(Icons.work_outline_rounded, 'No jobs yet'),
                for (final r in mine) requestCard(context, r, showOwner: true),
              ]);
            },
          );
        },
      );
}

class _TeamForm extends StatefulWidget {
  final Team? team; // لو موجود = تعديل
  const _TeamForm({this.team});
  @override
  State<_TeamForm> createState() => _TeamFormState();
}

class _TeamFormState extends State<_TeamForm> {
  late final _name = TextEditingController(text: widget.team?.name ?? '');
  late final _bio = TextEditingController(text: widget.team?.bio ?? '');
  late final _fee = TextEditingController(text: widget.team?.feeNote ?? '');
  late final _govs = <String>{...?widget.team?.governorates};
  bool _saving = false;

  Future<void> _save() async {
    if (_name.text.trim().isEmpty || _govs.isEmpty) {
      showMsg(context, 'Enter a team name and choose at least one governorate');
      return;
    }
    if (!await ensureProfileComplete(context)) return;
    setState(() => _saving = true);
    try {
      await SearchService().saveTeam(name: _name.text.trim(), bio: _bio.text.trim(), feeNote: _fee.text.trim(), governorates: _govs.toList(), isNew: widget.team == null);
      if (mounted) {
        showMsg(context, widget.team == null ? 'Team registered. Waiting for admin approval.' : 'Team updated');
        if (widget.team != null) Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) showMsg(context, 'Could not register: $e');
    }
    if (mounted) setState(() => _saving = false);
  }

  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(18), children: [
        if (widget.team == null) const AppCard(child: Row(children: [
          Icon(Icons.groups_rounded, color: AppColors.navy, size: 34),
          SizedBox(width: 12),
          Expanded(child: Text('Are you a search team? Register here to receive requests in the governorates you cover.', style: TextStyle(fontWeight: FontWeight.w600))),
        ])),
        const SizedBox(height: 14),
        AppCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          TextField(controller: _name, decoration: const InputDecoration(labelText: 'Team name')),
          const SizedBox(height: 10),
          TextField(controller: _bio, maxLines: 2, decoration: const InputDecoration(labelText: 'About the team')),
          const SizedBox(height: 10),
          TextField(controller: _fee, decoration: const InputDecoration(labelText: 'Usual fee (free text)', hintText: 'e.g. from 200 EGP')),
          const SizedBox(height: 14),
          const Text('Governorates you cover', style: TextStyle(fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          Wrap(spacing: 8, runSpacing: 4, children: [
            for (final g in popularGovernorates)
              FilterChip(label: Text(g), selected: _govs.contains(g), onSelected: (v) => setState(() => v ? _govs.add(g) : _govs.remove(g))),
          ]),
          const SizedBox(height: 14),
          SizedBox(width: double.infinity, child: ElevatedButton(onPressed: _saving ? null : _save, child: Text(widget.team == null ? 'Register team' : 'Save changes'))),
        ])),
      ]);
}
