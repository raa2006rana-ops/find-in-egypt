import 'dart:typed_data';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../data/constants.dart';
import '../models/report.dart';
import '../services/auth_service.dart';
import '../services/profile_service.dart';
import '../services/report_service.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/user_avatar.dart';
import 'report_details_screen.dart';

/// Account Information: بياناتي (اسم، موبايل، محافظة، صورة) + ملخص نشاطي + قايمة بلاغاتي مرتبة
class AccountScreen extends StatefulWidget {
  final bool required; // لو true: لازم يكمل بياناته قبل ما يخرج من الشاشة
  const AccountScreen({super.key, this.required = false});
  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _social = TextEditingController();
  String? _gov;
  Uint8List? _newPhoto;
  bool _loaded = false, _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _social.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    final x = await ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: 400, imageQuality: 60);
    if (x == null) return;
    final b = await x.readAsBytes();
    if (mounted) setState(() => _newPhoto = b);
  }

  String? _validatePhone(String? v) {
    final t = (v ?? '').replaceAll(RegExp(r'[\s-]'), '');
    if (t.isEmpty) return _social.text.trim().isEmpty ? 'Enter a phone number or a social media link' : null;
    final ok = RegExp(r'^(\+20|0020|0)?1[0125][0-9]{8}$').hasMatch(t);
    return ok ? null : 'Enter a valid Egyptian mobile number (e.g. 01012345678)';
  }

  String? _validateSocial(String? v) {
    final t = (v ?? '').trim();
    if (t.isEmpty) return _phone.text.trim().isEmpty ? 'Enter a phone number or a social media link' : null;
    return ProfileService.normalizeLink(t) == null ? 'Enter a valid link (e.g. facebook.com/yourname)' : null;
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      await ProfileService().save(name: _name.text.trim(), phone: _phone.text.replaceAll(RegExp(r'[\s-]'), ''), governorate: _gov ?? '', socialLink: ProfileService.normalizeLink(_social.text) ?? '', photo: _newPhoto);
      if (mounted) {
        _newPhoto = null;
        showMsg(context, 'Profile saved ✅');
        if (widget.required) Navigator.pop(context);
      }
    } catch (_) {
      if (mounted) showMsg(context, 'Something went wrong, please try again');
    }
    if (mounted) setState(() => _saving = false);
  }

  @override
  Widget build(BuildContext context) => PopScope(
        canPop: !widget.required,
        child: Scaffold(
        appBar: AppBar(
          title: Text(widget.required ? 'Complete your profile' : 'Account Information'),
          automaticallyImplyLeading: !widget.required,
          actions: [if (widget.required) TextButton(onPressed: () => AuthService().logout(), child: const Text('Log out'))],
        ),
        body: StreamBuilder<UserProfile>(
          stream: ProfileService().profile(),
          builder: (context, snap) {
            if (!snap.hasData) return const Center(child: CircularProgressIndicator());
            final p = snap.data!;
            if (!_loaded) { // أول مرة بس: نملا الحقول من Firestore
              _loaded = true;
              _name.text = p.name;
              _phone.text = p.phone;
              _social.text = p.socialLink;
              _gov = governorates.contains(p.governorate) ? p.governorate : null;
            }
            final shown = UserProfile(name: p.name, email: p.email, photoB64: p.photoB64);
            return ListView(padding: EdgeInsets.zero, children: [
              GradientHeader(
                height: 200,
                child: Center(
                  child: GestureDetector(
                    onTap: _pickPhoto,
                    child: Stack(alignment: Alignment.bottomRight, children: [
                      _newPhoto != null
                          ? Container(padding: const EdgeInsets.all(4), decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.white), child: CircleAvatar(radius: 50, backgroundImage: MemoryImage(_newPhoto!)))
                          : UserAvatar(shown, radius: 50),
                      const CircleAvatar(radius: 16, backgroundColor: AppColors.navy, child: Icon(Icons.camera_alt, size: 16, color: Colors.white)),
                    ]),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(18),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Center(child: Text('Tap the photo to change it', style: TextStyle(color: AppColors.grey, fontSize: 12))),
                  if (FirebaseAuth.instance.currentUser?.metadata.creationTime != null)
                    Center(child: Text('Member since ${fmtDate(FirebaseAuth.instance.currentUser!.metadata.creationTime!)}', style: const TextStyle(color: AppColors.navy, fontSize: 12, fontWeight: FontWeight.w600))),
                  const SizedBox(height: 14),
                  _Completeness(p),
                  const SizedBox(height: 16),
                  const Text('Personal details', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 10),
                  Form(
                    key: _form,
                    child: Column(children: [
                      TextFormField(controller: _name, decoration: const InputDecoration(hintText: 'Full Name', prefixIcon: Icon(Icons.person_outline, color: AppColors.sky)),
                          validator: (v) => (v == null || v.trim().isEmpty) ? 'Enter your name' : null),
                      const SizedBox(height: 12),
                      TextFormField(initialValue: p.email, enabled: false, decoration: const InputDecoration(prefixIcon: Icon(Icons.mail_outline, color: AppColors.sky))),
                      const SizedBox(height: 12),
                      TextFormField(controller: _phone, keyboardType: TextInputType.phone, validator: _validatePhone,
                          decoration: const InputDecoration(hintText: 'Phone number', prefixIcon: Icon(Icons.phone_outlined, color: AppColors.sky))),
                      const SizedBox(height: 12),
                      TextFormField(controller: _social, keyboardType: TextInputType.url, validator: _validateSocial,
                          decoration: const InputDecoration(hintText: 'Social media link (Facebook, Instagram, ...)', prefixIcon: Icon(Icons.link_rounded, color: AppColors.sky))),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        initialValue: _gov,
                        isExpanded: true,
                        decoration: const InputDecoration(hintText: 'Governorate (optional)', prefixIcon: Icon(Icons.place_outlined, color: AppColors.sky)),
                        items: [for (final g in governorates) DropdownMenuItem(value: g, child: Text(g))],
                        onChanged: (v) => setState(() => _gov = v),
                      ),
                    ]),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(color: AppColors.gold.withValues(alpha: .15), borderRadius: BorderRadius.circular(14)),
                    child: const Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Icon(Icons.info_outline, size: 18, color: AppColors.navy),
                      SizedBox(width: 8),
                      Expanded(child: Text('Required: your name, email and a phone number or a social media link. These details are visible to people who contact you about a report.', style: TextStyle(fontSize: 12, height: 1.35))),
                    ]),
                  ),
                  const SizedBox(height: 16),
                  GradientButton(label: 'Save Changes', icon: Icons.save_rounded, loading: _saving, onTap: _save),
                  const SizedBox(height: 26),
                  const Text('My activity', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 10),
                  const _Activity(),
                ]),
              ),
            ]);
          },
        ),
        ),
      );
}

/// ملخص الأرقام + قايمة البلاغات (الأحدث الأول)
class _Activity extends StatelessWidget {
  const _Activity();
  @override
  Widget build(BuildContext context) => StreamBuilder<List<Report>>(
        stream: ReportService().myReports(),
        builder: (context, snap) {
          if (!snap.hasData) return const Padding(padding: EdgeInsets.all(20), child: Center(child: CircularProgressIndicator()));
          final l = snap.data!;
          final lost = l.where((r) => r.isLost).length;
          final found = l.length - lost;
          final done = l.where((r) => r.status >= 3).length;
          return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              _stat('Total', l.length, Icons.description_outlined, AppColors.navy),
              const SizedBox(width: 10),
              _stat('Lost', lost, Icons.search_off_rounded, AppColors.red),
              const SizedBox(width: 10),
              _stat('Found', found, Icons.check_circle_outline, AppColors.green),
              const SizedBox(width: 10),
              _stat('Recovered', done, Icons.verified_outlined, AppColors.gold),
            ]),
            const SizedBox(height: 14),
            Wrap(spacing: 8, runSpacing: 6, children: [
              _badge('First Report', l.isNotEmpty),
              _badge('Good Finder', found > 0),
              _badge('Reunited', done > 0),
            ]),
            const SizedBox(height: 16),
            if (l.isEmpty)
              const EmptyState(Icons.history_rounded, 'No activity yet.\nYour reports will show up here.')
            else ...[
              Text('Latest reports (${l.length})', style: const TextStyle(color: AppColors.grey, fontSize: 13)),
              const SizedBox(height: 10),
              for (final r in l) ReportTile(r, showStatus: true, onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ReportDetailsScreen(id: r.id)))),
            ],
          ]);
        },
      );

  Widget _badge(String t, bool on) => Chip(
        avatar: Icon(on ? Icons.emoji_events : Icons.lock_outline, size: 16, color: on ? AppColors.gold : AppColors.grey),
        label: Text(t, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: on ? AppColors.text : AppColors.grey)),
        backgroundColor: on ? AppColors.gold.withValues(alpha: .15) : AppColors.field,
        side: BorderSide.none,
      );

  Widget _stat(String label, int n, IconData i, Color c) => Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), boxShadow: softShadow(.06)),
          child: Column(children: [
            Icon(i, color: c, size: 22),
            const SizedBox(height: 4),
            Text('$n', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: c)),
            Text(label, style: const TextStyle(fontSize: 10.5, color: AppColors.grey)),
          ]),
        ),
      );
}

/// شريط اكتمال البروفايل (اسم + موبايل + محافظة + صورة)
class _Completeness extends StatelessWidget {
  final UserProfile p;
  const _Completeness(this.p);
  @override
  Widget build(BuildContext context) {
    final done = [p.name.isNotEmpty, p.phone.isNotEmpty, p.governorate.isNotEmpty, p.photoBytes != null].where((e) => e).length;
    final v = done / 4;
    return AppCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Text('Profile completeness', style: TextStyle(fontWeight: FontWeight.w700)),
          const Spacer(),
          Text('${(v * 100).round()}%', style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.green)),
        ]),
        const SizedBox(height: 8),
        ClipRRect(borderRadius: BorderRadius.circular(8), child: LinearProgressIndicator(value: v, minHeight: 8, backgroundColor: AppColors.field, color: AppColors.green)),
        if (v < 1) const Padding(padding: EdgeInsets.only(top: 6), child: Text('Add your phone, governorate and photo so people can trust and reach you.', style: TextStyle(color: AppColors.grey, fontSize: 11))),
      ]),
    );
  }
}
