import 'package:flutter/material.dart';
import '../theme.dart';
import '../widgets/common.dart';

/// شاشة 1: Splash. خلفية غروب + أهرامات مرسومة بالكود (CustomPaint) + لوجو بأنيميشن.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        body: Container(
          width: double.infinity,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF0D2557), Color(0xFF3B6FC4), Color(0xFFF4B16B), Color(0xFFF7D9A0)],
                stops: [0, .45, .8, 1]),
          ),
          child: Stack(children: [
            const Positioned.fill(child: CustomPaint(painter: _PyramidPainter())),
            Center(
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: .6, end: 1),
                  duration: const Duration(milliseconds: 900),
                  curve: Curves.elasticOut,
                  builder: (_, v, c) => Transform.scale(scale: v, child: c),
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(26, 18, 26, 10),
                    decoration: BoxDecoration(color: Colors.white.withValues(alpha: .95), shape: BoxShape.circle, boxShadow: softShadow(.3)),
                    child: const AppLogo(size: 54),
                  ),
                ),
                const SizedBox(height: 22),
                const FadeIn(delayMs: 300, child: AppTitle(size: 38, light: true)),
                const SizedBox(height: 6),
                const FadeIn(delayMs: 500, child: Text('Smart Lost & Found Mobile Application', style: TextStyle(color: Colors.white70))),
                const SizedBox(height: 34),
                const SizedBox(width: 26, height: 26, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.4)),
              ]),
            ),
            const Positioned(
              bottom: 36, left: 0, right: 0,
              child: Text('Find It. Report It. Return It.', textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white, fontStyle: FontStyle.italic, fontWeight: FontWeight.w500)),
            ),
          ]),
        ),
      );
}

class _PyramidPainter extends CustomPainter {
  const _PyramidPainter();
  @override
  void paint(Canvas canvas, Size s) {
    final base = s.height * .78;
    void tri(double cx, double w, double h, Color a, Color b) {
      final left = Path()..moveTo(cx - w / 2, base)..lineTo(cx, base - h)..lineTo(cx, base)..close();
      final right = Path()..moveTo(cx + w / 2, base)..lineTo(cx, base - h)..lineTo(cx, base)..close();
      canvas.drawPath(left, Paint()..color = a);
      canvas.drawPath(right, Paint()..color = b);
    }
    tri(s.width * .72, s.width * .5, s.height * .2, const Color(0xFFD9A25A), const Color(0xFFB57F3E));
    tri(s.width * .3, s.width * .7, s.height * .27, const Color(0xFFE6B66B), const Color(0xFFC08A46));
    tri(s.width * .92, s.width * .3, s.height * .11, const Color(0xFFD9A25A), const Color(0xFFB57F3E));
    canvas.drawRect(Rect.fromLTWH(0, base, s.width, s.height - base),
        Paint()..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFFE8C68A), Color(0xFFC99A58)])
            .createShader(Rect.fromLTWH(0, base, s.width, s.height - base)));
  }
  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}
