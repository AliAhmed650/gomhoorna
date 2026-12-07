import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// ألوان التطبيق — غيّرها من هنا بس.
class C {
  static const bg = Color(0xFF150507);
  static const card = Color(0xFF2B0A0F);
  static const border = Color(0xFF5E1822);
  static const red = Color(0xFFE8283C);
  static const muted = Color(0xFFA29295);
  static const headerTop = Color(0xFF6E111C);
}

ThemeData buildTheme() {
  final base = ThemeData.dark(useMaterial3: true);
  return base.copyWith(
    scaffoldBackgroundColor: C.bg,
    colorScheme: base.colorScheme.copyWith(primary: C.red, surface: C.card),
    textTheme: GoogleFonts.cairoTextTheme(base.textTheme),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: const Color(0xFF1E070B),
      indicatorColor: C.card,
      labelTextStyle: WidgetStatePropertyAll(
        GoogleFonts.cairo(fontSize: 12, fontWeight: FontWeight.w700),
      ),
    ),
  );
}
