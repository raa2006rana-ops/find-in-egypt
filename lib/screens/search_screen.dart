import 'package:flutter/material.dart';
import '../data/constants.dart';
import '../models/report.dart';
import '../services/report_service.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'item_details_screen.dart';

/// شاشة 7: Search & Filters
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});
  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _q = TextEditingController();
  String? _type; // null = الاتنين
  String? _category, _gov;
  int _days = 0; // 0 = أي وقت

  void _search() => Navigator.push(
      context,
      MaterialPageRoute(
          builder: (_) => SearchResultsScreen(query: _q.text.trim(), type: _type, category: _category, gov: _gov, days: _days)));

  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(18), children: [
        const Text('Search', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
        const SizedBox(height: 14),
        TextField(controller: _q, onSubmitted: (_) => _search(),
            decoration: const InputDecoration(hintText: 'Search for items...', prefixIcon: Icon(Icons.search))),
        const SizedBox(height: 16),
        Row(children: [
          Expanded(child: _chip('All', _type == null, AppColors.navy, () => setState(() => _type = null))),
          const SizedBox(width: 8),
          Expanded(child: _chip('Lost', _type == 'lost', AppColors.red, () => setState(() => _type = 'lost'))),
          const SizedBox(width: 8),
          Expanded(child: _chip('Found', _type == 'found', AppColors.green, () => setState(() => _type = 'found'))),
        ]),
        const SizedBox(height: 18),
        _dd('Category', _category, ['All Categories', ...categories], (v) => setState(() => _category = v == 'All Categories' ? null : v)),
        const SizedBox(height: 14),
        _dd('Governorate', _gov, ['All Governorates', ...governorates], (v) => setState(() => _gov = v == 'All Governorates' ? null : v)),
        const SizedBox(height: 14),
        const Text('Date Range', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
        const SizedBox(height: 6),
        Wrap(spacing: 8, children: [
          for (final e in {0: 'Any Date', 1: 'Today', 7: 'Last 7 days', 30: 'Last 30 days'}.entries)
            ChoiceChip(label: Text(e.value), selected: _days == e.key, onSelected: (_) => setState(() => _days = e.key), selectedColor: AppColors.navy.withValues(alpha: .15)),
        ]),
        const SizedBox(height: 26),
        GradientButton(label: 'Search', icon: Icons.search_rounded, onTap: _search),
      ]);

  Widget _chip(String t, bool on, Color c, VoidCallback f) => GestureDetector(
        onTap: f,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(color: on ? c : Colors.white, borderRadius: BorderRadius.circular(14), boxShadow: softShadow(.05)),
          child: Center(child: Text(t, style: TextStyle(color: on ? Colors.white : AppColors.text, fontWeight: FontWeight.w700))),
        ),
      );

  Widget _dd(String label, String? v, List<String> items, ValueChanged<String?> f) =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
        const SizedBox(height: 6),
        DropdownButtonFormField<String>(
          initialValue: v ?? items.first,
          isExpanded: true,
          decoration: const InputDecoration(),
          items: [for (final i in items) DropdownMenuItem(value: i, child: Text(i))],
          onChanged: f,
        ),
      ]);
}

/// شاشة 8: Search Results (الفلترة بتتم في التطبيق على نتيجة Firestore)
/// البحث: كل كلمة في الـ query لازم تكون موجودة في (الاسم / الوصف / القسم / المدينة / المحافظة)،
/// من غير حساسية لحروف كبيرة/صغيرة، وبيشمل البلاغات المحلولة. الفلاتر الشغالة بتظهر كـ chips وتقدري تشيليها.
class SearchResultsScreen extends StatefulWidget {
  final String title, query;
  final String? type, category, gov;
  final int days;
  const SearchResultsScreen({super.key, this.title = 'Search Results', this.query = '', this.type, this.category, this.gov, this.days = 0});
  @override
  State<SearchResultsScreen> createState() => _SearchResultsScreenState();
}

class _SearchResultsScreenState extends State<SearchResultsScreen> {
  late String _query = widget.query;
  late String? _type = widget.type, _category = widget.category, _gov = widget.gov;
  late int _days = widget.days;

  String _norm(String s) => s.toLowerCase().replaceAll(RegExp(r'\s+'), ' ').trim();

  bool _match(Report r) {
    if (_type != null && r.type != _type) return false;
    if (_category != null && r.category != _category) return false;
    if (_gov != null && r.governorate != _gov) return false;
    if (_days > 0 && DateTime.now().difference(r.date).inDays >= _days) return false;
    final q = _norm(_query);
    if (q.isNotEmpty) {
      final hay = _norm('${r.itemName} ${r.description} ${r.category} ${r.city} ${r.governorate}');
      final compact = hay.replaceAll(' ', '');
      // كل كلمة لازم تظهر (ولو كتبها ملزوقة/مفصولة: black bag = blackbag)
      for (final w in q.split(' ')) {
        if (!hay.contains(w) && !compact.contains(w)) return false;
      }
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final chips = <Widget>[
      if (_query.isNotEmpty) _chip('"$_query"', () => setState(() => _query = '')),
      if (_type != null) _chip(_type == 'lost' ? 'Lost' : 'Found', () => setState(() => _type = null)),
      if (_category != null) _chip(_category!, () => setState(() => _category = null)),
      if (_gov != null) _chip(_gov!, () => setState(() => _gov = null)),
      if (_days > 0) _chip('Last $_days day(s)', () => setState(() => _days = 0)),
    ];
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: StreamBuilder<List<Report>>(
        stream: ReportService().allReports(),
        builder: (context, snap) {
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          final list = snap.data!.where(_match).toList();
          return ListView(padding: const EdgeInsets.all(18), children: [
            if (chips.isNotEmpty) ...[
              Wrap(spacing: 8, runSpacing: 4, children: chips),
              const SizedBox(height: 6),
            ],
            Text('${list.length} results found (of ${snap.data!.length} reports)', style: const TextStyle(color: AppColors.grey)),
            const SizedBox(height: 12),
            if (list.isEmpty) const EmptyState(Icons.search_off_rounded, 'No results found.\nTry removing a filter above.'),
            for (final r in list) ReportTile(r, onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ItemDetailsScreen(id: r.id)))),
          ]);
        },
      ),
    );
  }

  Widget _chip(String t, VoidCallback onDel) => Chip(
        label: Text(t, style: const TextStyle(fontSize: 12)),
        deleteIcon: const Icon(Icons.close, size: 16),
        onDeleted: onDel,
        backgroundColor: AppColors.navy.withValues(alpha: .08),
        side: BorderSide.none,
      );
}
