import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../data/constants.dart';
import '../models/report.dart';
import '../services/profile_gate.dart';
import '../services/report_service.dart';
import '../theme.dart';
import '../widgets/common.dart';

/// شاشة 5 + 6: نموذج الإبلاغ (مفقود / موجود) - نفس الشاشة بتتغير ألوانها حسب النوع
class ReportFormScreen extends StatefulWidget {
  final bool lost;
  final Report? existing; // لو موجود = وضع التعديل (Edit)
  const ReportFormScreen({super.key, required this.lost, this.existing});
  @override
  State<ReportFormScreen> createState() => _ReportFormScreenState();
}

class _ReportFormScreenState extends State<ReportFormScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _desc = TextEditingController();
  final _city = TextEditingController();
  late bool _lost = widget.existing?.isLost ?? widget.lost;
  bool get _editing => widget.existing != null;
  String? _category;
  String? _gov;
  String? _cityChoice; // اختيار المدينة من القائمة (أو Other)
  DateTime _date = DateTime.now();
  Uint8List? _image;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    if (e != null) {
      _name.text = e.itemName;
      _desc.text = e.description;
      _city.text = e.city;
      _category = categories.contains(e.category) ? e.category : null;
      _gov = governorates.contains(e.governorate) ? e.governorate : null;
      final list = citiesByGovernorate[_gov] ?? const <String>[];
      if (e.city.isNotEmpty) _cityChoice = list.contains(e.city) ? e.city : otherPlace;
      _date = e.date;
      _image = e.imageBytes; // الصورة الحالية (ممكن تتغير)
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _desc.dispose();
    _city.dispose();
    super.dispose();
  }

  String get _cityValue => _cityChoice == otherPlace ? _city.text.trim() : (_cityChoice ?? '');

  Future<void> _pickImage(ImageSource src) async {
    // بنصغّر الصورة عشان تتخزن في Firestore (حد الدوكيومنت 1MB)
    final x = await ImagePicker().pickImage(source: src, maxWidth: 640, imageQuality: 50);
    if (x == null) return;
    final b = await x.readAsBytes();
    if (mounted) setState(() => _image = b);
  }

  void _photoSheet() => showModalBottomSheet(
        context: context,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
        builder: (_) => SafeArea(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            ListTile(leading: const Icon(Icons.photo_camera_outlined), title: const Text('Take a photo'), onTap: () { Navigator.pop(context); _pickImage(ImageSource.camera); }),
            ListTile(leading: const Icon(Icons.photo_library_outlined), title: const Text('Choose from gallery'), onTap: () { Navigator.pop(context); _pickImage(ImageSource.gallery); }),
          ]),
        ),
      );

  Future<void> _pickDate() async {
    final d = await showDatePicker(context: context, initialDate: _date, firstDate: DateTime(2020), lastDate: DateTime.now());
    if (d != null) setState(() => _date = d);
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    if (!_editing && !await ensureProfileComplete(context)) return; // لازم بيانات تواصل قبل أي بلاغ جديد
    if (!mounted) return;
    setState(() => _saving = true);
    try {
      if (_editing) {
        await ReportService().update(widget.existing!.id,
            itemName: _name.text.trim(), category: _category!, description: _desc.text.trim(),
            governorate: _gov ?? '', city: _cityValue, date: _date, image: _image);
        if (!mounted) return;
        Navigator.pop(context);
        showMsg(context, 'Report updated ✅');
        return;
      }
      await ReportService().create(
        type: _lost ? 'lost' : 'found', itemName: _name.text.trim(), category: _category!,
        description: _desc.text.trim(), governorate: _gov ?? '', city: _cityValue, date: _date, image: _image);
      if (!mounted) return;
      Navigator.pop(context);
      showMsg(context, 'Report submitted ✅');
    } catch (e) {
      if (mounted) showMsg(context, 'Something went wrong, please try again');
    }
    if (mounted) setState(() => _saving = false);
  }

  @override
  Widget build(BuildContext context) {
    final color = _lost ? AppColors.red : AppColors.green;
    return Scaffold(
      appBar: AppBar(title: Text(_editing ? 'Edit Report' : (_lost ? 'Report Lost Item' : 'Report Found Item'))),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Form(
          key: _form,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            if (!_editing) Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: softShadow(.05)),
              child: Row(children: [
                _Toggle('Lost Item', _lost, AppColors.red, () => setState(() => _lost = true)),
                _Toggle('Found Item', !_lost, AppColors.green, () => setState(() => _lost = false)),
              ]),
            ),
            const SizedBox(height: 18),
            GestureDetector(
              onTap: _photoSheet,
              child: Container(
                height: 170,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: .06),
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: color.withValues(alpha: .4), width: 1.5),
                  image: _image == null ? null : DecorationImage(image: MemoryImage(_image!), fit: BoxFit.cover),
                ),
                child: _image != null
                    ? null
                    : Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                        Icon(Icons.add_a_photo_outlined, size: 38, color: color),
                        const SizedBox(height: 8),
                        Text(_editing ? 'Add / change photo' : 'Add Photo', style: TextStyle(color: color, fontWeight: FontWeight.w700)),
                        const Text('Tap to upload or take a photo', style: TextStyle(color: AppColors.grey, fontSize: 12)),
                      ]),
              ),
            ),
            const SizedBox(height: 18),
            _label('Item Name *'),
            TextFormField(controller: _name, decoration: const InputDecoration(hintText: 'e.g. Mobile Phone'),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Enter the item name' : null),
            const SizedBox(height: 14),
            _label('Category *'),
            DropdownButtonFormField<String>(
              initialValue: _category,
              decoration: const InputDecoration(hintText: 'Select Category'),
              items: [for (final c in categories) DropdownMenuItem(value: c, child: Row(children: [Icon(categoryIcon(c), size: 18, color: AppColors.navy), const SizedBox(width: 10), Text(c)]))],
              onChanged: (v) => setState(() => _category = v),
              validator: (v) => v == null ? 'Choose a category' : null,
            ),
            const SizedBox(height: 14),
            _label('Governorate *'),
            DropdownButtonFormField<String>(
              initialValue: _gov,
              decoration: const InputDecoration(hintText: 'Select Governorate'),
              items: [for (final g in governorates) DropdownMenuItem(value: g, child: Text(g))],
              onChanged: (v) => setState(() { _gov = v; _cityChoice = null; _city.clear(); }), // تغيير المحافظة بيصفّر المدينة
              validator: (v) => v == null ? 'Choose a governorate' : null,
            ),
            const SizedBox(height: 14),
            _label('City / Area *'),
            DropdownButtonFormField<String>(
              key: ValueKey(_gov), // عشان القائمة تتحدث لما المحافظة تتغير
              initialValue: _cityChoice,
              isExpanded: true,
              decoration: InputDecoration(hintText: _gov == null ? 'Select a governorate first' : 'Select City / Area'),
              items: [for (final c in [...(citiesByGovernorate[_gov] ?? const <String>[]), if (_gov != null) otherPlace]) DropdownMenuItem(value: c, child: Text(c))],
              onChanged: _gov == null ? null : (v) => setState(() => _cityChoice = v),
              validator: (v) => v == null ? 'Choose a city / area' : null,
            ),
            if (_cityChoice == otherPlace) ...[
              const SizedBox(height: 10),
              TextFormField(
                controller: _city,
                decoration: InputDecoration(hintText: 'Type the area inside ${_gov ?? 'the governorate'}'),
                validator: (v) => (v == null || v.trim().length < 3) ? 'Enter the area name' : null,
              ),
            ],
            const SizedBox(height: 14),
            _label(_lost ? 'Date lost' : 'Date found'),
            InkWell(
              onTap: _pickDate,
              borderRadius: BorderRadius.circular(14),
              child: InputDecorator(
                decoration: const InputDecoration(prefixIcon: Icon(Icons.calendar_today_outlined, size: 20)),
                child: Text(fmtDate(_date)),
              ),
            ),
            const SizedBox(height: 14),
            _label('Description *'),
            TextFormField(controller: _desc, maxLines: 4, decoration: const InputDecoration(hintText: 'Describe the item in detail'),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Enter a description' : null),
            const SizedBox(height: 24),
            GradientButton(label: _editing ? 'Save Changes' : 'Submit Report', icon: _editing ? Icons.save_rounded : Icons.send_rounded, loading: _saving, onTap: _submit,
                gradient: _lost ? AppColors.lostGradient : AppColors.foundGradient),
            const SizedBox(height: 20),
          ]),
        ),
      ),
    );
  }

  Widget _label(String t) => Padding(padding: const EdgeInsets.only(bottom: 6, left: 2), child: Text(t, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)));
}

class _Toggle extends StatelessWidget {
  final String t;
  final bool on;
  final Color c;
  final VoidCallback onTap;
  const _Toggle(this.t, this.on, this.c, this.onTap);
  @override
  Widget build(BuildContext context) => Expanded(
        child: GestureDetector(
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(color: on ? c : Colors.transparent, borderRadius: BorderRadius.circular(13)),
            child: Center(child: Text(t, style: TextStyle(color: on ? Colors.white : AppColors.grey, fontWeight: FontWeight.w700))),
          ),
        ),
      );
}
