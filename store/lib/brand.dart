import 'package:flutter/material.dart';

/// ألوان «واحة ستوديو»، نفس ألوان تطبيق واحة.
class B {
  static const brand = Color(0xFF0E9AA0);
  static const brandDark = Color(0xFF0B6E7A);
  static const deep = Color(0xFF0B5F6B);
  static const sun = Color(0xFFFFC83D);
  static const lav = Color(0xFF8B7CF6);
  static const sand = Color(0xFFF6E3B4);
  static const coral = Color(0xFFFF5A3C);
  static const cream = Color(0xFFF2FAF8);
  static const ink = Color(0xFF10343C);
  static const muted = Color(0xFF4A6A70);
  static const soft = Color(0xFFE3F5F3);
  static const line = Color(0xFFDDEFEC);
  static const dash = Color(0xFF9CCFCB);
  static const mint = Color(0xFFD9F3EF);
  static const barGradient = LinearGradient(
    begin: Alignment.topRight,
    end: Alignment.bottomLeft,
    colors: [Color(0xFF14B8A6), Color(0xFF0B6E7A)],
  );
}

ThemeData wahaTheme() {
  final base = ThemeData(
    useMaterial3: true,
    fontFamily: 'Baloo',
    colorScheme: ColorScheme.fromSeed(seedColor: B.brand, primary: B.brand, surface: B.cream),
    scaffoldBackgroundColor: B.cream,
  );
  return base.copyWith(
    textTheme: base.textTheme.apply(bodyColor: B.ink, displayColor: B.ink, fontFamily: 'Baloo'),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
  );
}

const _west = '0123456789';
const _east = '٠١٢٣٤٥٦٧٨٩';

/// يحوّل الأرقام إلى الأرقام العربية المشرقية: 0.20.0 ← ٠.٢٠.٠
String ar(Object v) {
  final s = v.toString();
  final b = StringBuffer();
  for (final ch in s.split('')) {
    final i = _west.indexOf(ch);
    b.write(i >= 0 ? _east[i] : ch);
  }
  return b.toString();
}

/// حجم الملف بالميغابايت: ٥٢ م.ب
String mb(int bytes) {
  final v = bytes / (1024 * 1024);
  return '${ar(v >= 10 ? v.round() : (v * 10).round() / 10)} م.ب';
}

/// يعزل الرقم عن النص العربي حوله حتى لا تختلط النقاط والأرقام (٠.٢٠.٠).
String isolate(String s) => '\u2066$s\u2069';
