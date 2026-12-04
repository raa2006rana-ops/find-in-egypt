import 'package:flutter/material.dart';

/// الألوان والستايل العام للتطبيق
class AppColors {
  static const navy = Color(0xFF16397F); // أزرق ملكي
  static const navyDark = Color(0xFF0D2557);
  static const sky = Color(0xFF4F8EDC);
  static const red = Color(0xFFEF4B4B); // Lost
  static const redDark = Color(0xFFC62F3A);
  static const green = Color(0xFF22A06B); // Found
  static const greenDark = Color(0xFF14804F);
  static const gold = Color(0xFFF2B33D); // لمسة ذهبية (فرعوني)
  static const bg = Color(0xFFF3F6FC);
  static const field = Color(0xFFEFF3FA);
  static const text = Color(0xFF16213A);
  static const grey = Color(0xFF8590A6);
  static const line = Color(0xFFE3E9F4);

  static const mainGradient = LinearGradient(
      begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [navy, sky]);
  static const lostGradient = LinearGradient(
      begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFFFF6B6B), redDark]);
  static const foundGradient = LinearGradient(
      begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF38C98A), greenDark]);
}

List<BoxShadow> softShadow([double o = .08]) =>
    [BoxShadow(color: AppColors.navy.withValues(alpha: o), blurRadius: 18, offset: const Offset(0, 6))];

ThemeData buildTheme() {
  final base = ThemeData(
    useMaterial3: true,
    fontFamily: 'Poppins',
    scaffoldBackgroundColor: AppColors.bg,
    colorScheme: ColorScheme.fromSeed(seedColor: AppColors.navy, primary: AppColors.navy),
  );
  return base.copyWith(
    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.bg,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
      foregroundColor: AppColors.text,
      titleTextStyle: const TextStyle(fontFamily: 'Poppins', fontSize: 17, fontWeight: FontWeight.w600, color: AppColors.text),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.navy,
        foregroundColor: Colors.white,
        elevation: 0,
        minimumSize: const Size.fromHeight(54),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: const TextStyle(fontFamily: 'Poppins', fontSize: 16, fontWeight: FontWeight.w600),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 14),
      hintStyle: const TextStyle(color: AppColors.grey, fontSize: 14),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AppColors.line)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AppColors.line)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AppColors.navy, width: 1.6)),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Colors.white,
      indicatorColor: AppColors.navy.withValues(alpha: .1),
      labelTextStyle: WidgetStatePropertyAll(const TextStyle(fontFamily: 'Poppins', fontSize: 11, fontWeight: FontWeight.w500)),
    ),
  );
}
