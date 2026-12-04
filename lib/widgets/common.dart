import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../data/constants.dart';
import '../models/report.dart';
import '../theme.dart';

/// لوجو التطبيق: دبوس موقع بيه شنطة
class AppLogo extends StatelessWidget {
  final double size;
  final Color pin;
  const AppLogo({super.key, this.size = 60, this.pin = AppColors.red});
  @override
  Widget build(BuildContext context) => SizedBox(
        width: size * 1.2,
        height: size * 1.4,
        child: Stack(alignment: Alignment.topCenter, children: [
          Icon(Icons.location_on, size: size * 1.4, color: pin),
          Positioned(top: size * 0.27, child: Icon(Icons.shopping_bag, size: size * 0.56, color: Colors.white)),
        ]),
      );
}

class AppTitle extends StatelessWidget {
  final double size;
  final bool light;
  const AppTitle({super.key, this.size = 28, this.light = false});
  @override
  Widget build(BuildContext context) {
    TextStyle s(Color c) => TextStyle(color: c, fontSize: size, fontWeight: FontWeight.w800, letterSpacing: -.5);
    return Text.rich(TextSpan(children: [
      TextSpan(text: 'Find In ', style: s(light ? Colors.white : AppColors.navy)),
      TextSpan(text: 'Egypt', style: s(light ? AppColors.gold : AppColors.red)),
    ]));
  }
}

/// خلفية متدرجة بدوايرعليها لمسة جمالية (بنستخدمها في الهيدرز)
class GradientHeader extends StatelessWidget {
  final double height;
  final Widget child;
  final Gradient gradient;
  const GradientHeader({super.key, required this.height, required this.child, this.gradient = AppColors.mainGradient});
  @override
  Widget build(BuildContext context) => Container(
        height: height,
        width: double.infinity,
        decoration: BoxDecoration(
            gradient: gradient,
            borderRadius: const BorderRadius.vertical(bottom: Radius.circular(36))),
        child: Stack(children: [
          Positioned(right: -40, top: -30, child: _circle(150, .08)),
          Positioned(left: -30, bottom: -50, child: _circle(130, .06)),
          Positioned(right: 60, bottom: 20, child: _circle(40, .1)),
          child,
        ]),
      );
  Widget _circle(double s, double o) =>
      Container(width: s, height: s, decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withValues(alpha: o)));
}

/// أنيميشن ظهور تدريجي (Fade + حركة لفوق) بيدي إحساس حلو للشاشات
class FadeIn extends StatelessWidget {
  final Widget child;
  final int delayMs;
  const FadeIn({super.key, required this.child, this.delayMs = 0});
  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: Duration(milliseconds: 450 + delayMs),
        curve: Curves.easeOutCubic,
        builder: (_, v, c) => Opacity(opacity: v, child: Transform.translate(offset: Offset(0, 18 * (1 - v)), child: c)),
        child: child,
      );
}

class AppField extends StatefulWidget {
  final TextEditingController controller;
  final String hint;
  final IconData icon;
  final bool obscure;
  final TextInputType? keyboard;
  final String? Function(String?)? validator;
  const AppField({super.key, required this.controller, required this.hint, required this.icon,
      this.obscure = false, this.keyboard, this.validator});
  @override
  State<AppField> createState() => _AppFieldState();
}

class _AppFieldState extends State<AppField> {
  late bool _hidden = widget.obscure;
  @override
  Widget build(BuildContext context) => TextFormField(
        controller: widget.controller,
        obscureText: _hidden,
        keyboardType: widget.keyboard,
        validator: widget.validator,
        decoration: InputDecoration(
          hintText: widget.hint,
          prefixIcon: Icon(widget.icon, color: AppColors.sky, size: 21),
          suffixIcon: widget.obscure
              ? IconButton(
                  icon: Icon(_hidden ? Icons.visibility_off_outlined : Icons.visibility_outlined, size: 20, color: AppColors.grey),
                  onPressed: () => setState(() => _hidden = !_hidden))
              : null,
        ),
      );
}

/// زرار متدرج بلون (بيستخدم في الإبلاغ والأزرار الرئيسية)
class GradientButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final Gradient gradient;
  final bool loading;
  final IconData? icon;
  const GradientButton({super.key, required this.label, this.onTap, this.gradient = AppColors.mainGradient, this.loading = false, this.icon});
  @override
  Widget build(BuildContext context) => Opacity(
        opacity: onTap == null ? .6 : 1,
        child: Container(
          height: 54,
          decoration: BoxDecoration(gradient: gradient, borderRadius: BorderRadius.circular(16), boxShadow: softShadow(.18)),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: loading ? null : onTap,
              child: Center(
                child: loading
                    ? const SizedBox(height: 22, width: 22, child: CircularProgressIndicator(strokeWidth: 2.4, color: Colors.white))
                    : Row(mainAxisSize: MainAxisSize.min, children: [
                        if (icon != null) ...[Icon(icon, color: Colors.white, size: 20), const SizedBox(width: 8)],
                        Text(label, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
                      ]),
              ),
            ),
          ),
        ),
      );
}

class GoogleButton extends StatelessWidget {
  final VoidCallback? onTap;
  const GoogleButton({super.key, this.onTap});
  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
            backgroundColor: Colors.white,
            side: const BorderSide(color: AppColors.line),
            minimumSize: const Size.fromHeight(54),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
        icon: const Text('G', style: TextStyle(color: Color(0xFFDB4437), fontWeight: FontWeight.w900, fontSize: 20)),
        label: const Text('Continue with Google', style: TextStyle(color: AppColors.text, fontWeight: FontWeight.w500)),
      );
}

void showMsg(BuildContext c, String m) => ScaffoldMessenger.of(c).showSnackBar(SnackBar(
    content: Text(m), behavior: SnackBarBehavior.floating, backgroundColor: AppColors.navyDark,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))));

/// كارت أبيض بظل ناعم
class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final VoidCallback? onTap;
  const AppCard({super.key, required this.child, this.padding = const EdgeInsets.all(14), this.onTap});
  @override
  Widget build(BuildContext context) => Container(
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: softShadow(.06)),
        child: Material(
          color: Colors.transparent,
          child: InkWell(borderRadius: BorderRadius.circular(20), onTap: onTap, child: Padding(padding: padding, child: child)),
        ),
      );
}

/// شارة Lost / Found / حالة
class Pill extends StatelessWidget {
  final String text;
  final Color color;
  const Pill(this.text, this.color, {super.key});
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
        decoration: BoxDecoration(color: color.withValues(alpha: .12), borderRadius: BorderRadius.circular(20)),
        child: Text(text, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w700)),
      );
}

/// صورة البلاغ (أو أيقونة القسم لو مفيش صورة)
class ReportImage extends StatelessWidget {
  final Report r;
  final double size;
  final double radius;
  const ReportImage(this.r, {super.key, this.size = 60, this.radius = 14});
  @override
  Widget build(BuildContext context) {
    final bytes = r.imageBytes;
    final c = r.isLost ? AppColors.red : AppColors.green;
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: bytes != null
          ? Image.memory(bytes, width: size, height: size, fit: BoxFit.cover)
          : Container(
              width: size, height: size,
              decoration: BoxDecoration(gradient: LinearGradient(colors: [c.withValues(alpha: .15), c.withValues(alpha: .05)])),
              child: Icon(categoryIcon(r.category), color: c, size: size * .45)),
    );
  }
}

String timeAgo(DateTime d) {
  final diff = DateTime.now().difference(d);
  if (diff.inMinutes < 1) return 'just now';
  if (diff.inHours < 1) return '${diff.inMinutes} min ago';
  if (diff.inDays < 1) return '${diff.inHours} h ago';
  if (diff.inDays < 7) return '${diff.inDays} days ago';
  return '${(diff.inDays / 7).floor()} wk ago';
}

String fmtDate(DateTime d) {
  const m = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
  return '${m[d.month - 1]} ${d.day}, ${d.year}';
}

/// صف بلاغ في القوائم
class ReportTile extends StatelessWidget {
  final Report r;
  final VoidCallback onTap;
  final bool showStatus;
  const ReportTile(this.r, {super.key, required this.onTap, this.showStatus = false});
  @override
  Widget build(BuildContext context) {
    final c = r.isLost ? AppColors.red : AppColors.green;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: AppCard(
        onTap: onTap,
        padding: const EdgeInsets.all(10),
        child: Row(children: [
          ReportImage(r, size: 64),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(r.itemName, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
              const SizedBox(height: 4),
              Row(children: [
                Pill(r.isLost ? 'Lost' : 'Found', c),
                const SizedBox(width: 6),
                if (r.status >= 3)
                  const Pill('✓ Recovered', AppColors.green)
                else if (showStatus)
                  Pill(r.statusLabel, AppColors.navy),
              ]),
              const SizedBox(height: 5),
              Row(children: [
                const Icon(Icons.place_outlined, size: 14, color: AppColors.grey),
                const SizedBox(width: 3),
                Expanded(child: Text(r.place.isEmpty ? '-' : r.place, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: AppColors.grey, fontSize: 12))),
                Text(timeAgo(r.createdAt), style: const TextStyle(color: AppColors.grey, fontSize: 11)),
              ]),
            ]),
          ),
          const Icon(Icons.chevron_right, color: AppColors.grey),
        ]),
      ),
    );
  }
}

/// حالة فاضية لطيفة
class EmptyState extends StatelessWidget {
  final IconData icon;
  final String text;
  const EmptyState(this.icon, this.text, {super.key});
  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Transform.rotate(angle: -math.pi / 24, child: Icon(icon, size: 56, color: AppColors.sky.withValues(alpha: .5))),
            const SizedBox(height: 10),
            Text(text, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.grey)),
          ]),
        ),
      );
}
