import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/profile_gate.dart';
import '../services/profile_service.dart';
import '../theme.dart';
import 'common.dart';

/// Contact dialog مشترك (بلاغات + طلبات المساعدة): اسم + إيميل + موبايل (اتصال/واتساب) + لينك.
/// قبلها بيتأكد إن بروفايل المستخدم الحالي كامل.
Future<void> showContactDialog(BuildContext context, {required String userId, String fallbackName = '', String fallbackEmail = ''}) async {
  if (!await ensureProfileComplete(context)) return;
  if (!context.mounted) return;
  showDialog(
    context: context,
    builder: (_) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      title: const Text('Contact'),
      content: FutureBuilder<ContactInfo>(
        future: ProfileService().contactFor(userId),
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) return const SizedBox(height: 40, child: Center(child: CircularProgressIndicator()));
          final c = snap.data ?? const ContactInfo();
          final name = c.name.isNotEmpty ? c.name : (fallbackName.isEmpty ? 'User' : fallbackName);
          final email = c.email.isNotEmpty ? c.email : fallbackEmail;
          Widget row(IconData i, String t) => Padding(padding: const EdgeInsets.only(bottom: 6), child: Row(children: [Icon(i, size: 18, color: AppColors.sky), const SizedBox(width: 8), Expanded(child: SelectableText(t))]));
          return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
            const SizedBox(height: 8),
            if (email.isNotEmpty) row(Icons.mail_outline, email),
            if (c.phone.isNotEmpty) row(Icons.phone_outlined, c.phone),
            if (c.socialLink.isNotEmpty) row(Icons.link_rounded, c.socialLink),
            if (c.phone.isEmpty && c.socialLink.isEmpty)
              const Text('This person has not added a phone or link yet.', style: TextStyle(color: AppColors.grey, fontSize: 12)),
            const SizedBox(height: 8),
            Wrap(spacing: 8, children: [
              if (c.phone.isNotEmpty) ActionChip(avatar: const Icon(Icons.call, size: 16), label: const Text('Call'), onPressed: () => launchUrl(Uri.parse('tel:${c.phone}'))),
              if (c.phone.isNotEmpty) ActionChip(avatar: const Icon(Icons.chat, size: 16), label: const Text('WhatsApp'), onPressed: () => launchUrl(Uri.parse('https://wa.me/${_waNumber(c.phone)}'), mode: LaunchMode.externalApplication)),
              if (c.socialLink.isNotEmpty) ActionChip(avatar: const Icon(Icons.open_in_new, size: 16), label: const Text('Open link'), onPressed: () => launchUrl(Uri.parse(c.socialLink), mode: LaunchMode.externalApplication)),
            ]),
          ]);
        },
      ),
      actions: [
        TextButton(
            onPressed: () async {
              final c = await ProfileService().contactFor(userId);
              final e = c.email.isNotEmpty ? c.email : fallbackEmail;
              await Clipboard.setData(ClipboardData(text: e));
              if (context.mounted) { Navigator.pop(context); showMsg(context, 'Email copied'); }
            },
            child: const Text('Copy email')),
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
      ],
    ),
  );
}

/// رقم مصري -> صيغة دولية لـ WhatsApp (01012345678 -> 201012345678)
String _waNumber(String p) {
  var d = p.replaceAll(RegExp(r'[^0-9]'), '');
  if (d.startsWith('0020')) d = d.substring(2);
  if (d.startsWith('0')) d = '20${d.substring(1)}';
  return d;
}
