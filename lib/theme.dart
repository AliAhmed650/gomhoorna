import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// ألوان التطبيق (أزرق وذهبي زي الإعلان) — غيّرها من هنا بس.
class C {
  static const bg = Color(0xFF0A1B4D); // خلفية كحلي
  static const bg2 = Color(0xFF14398F); // أزرق أفتح للتدرج
  static const card = Color(0xFF12307F); // كروت الشاشات الداخلية
  static const border = Color(0xFF2B4FB5);
  static const primary = Color(0xFF2F6BFF); // أزرق الأزرار
  static const accent = Color(0xFFFFC72C); // الذهبي
  static const danger = Color(0xFFE5484D); // أحمر (هبوط / مباشر)
  static const muted = Color(0xFFA9B8E0);
  static const tile = Color(0xFFF1F4FB); // مربعات الرئيسية
  static const navy = Color(0xFF0B2260); // نص على الخلفية الفاتحة
  static const headerTop = Color(0xFF1448B8);
}

ThemeData buildTheme() {
  final base = ThemeData.dark(useMaterial3: true);
  return base.copyWith(
    scaffoldBackgroundColor: C.bg,
    colorScheme: base.colorScheme.copyWith(primary: C.primary, surface: C.card),
    textTheme: GoogleFonts.cairoTextTheme(base.textTheme),
    appBarTheme: AppBarTheme(
      backgroundColor: C.headerTop,
      foregroundColor: Colors.white,
      centerTitle: true,
      titleTextStyle: GoogleFonts.cairo(fontSize: 20, fontWeight: FontWeight.w800),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: const Color(0xFFF4F6FC),
      indicatorColor: const Color(0xFFDCE6FF),
      height: 72,
      iconTheme: WidgetStateProperty.resolveWith((s) => IconThemeData(
            size: 28,
            color: s.contains(WidgetState.selected) ? C.primary : const Color(0xFF6B7595),
          )),
      labelTextStyle: WidgetStateProperty.resolveWith((s) => GoogleFonts.cairo(
            fontSize: 12,
            fontWeight: FontWeight.w800,
            color: s.contains(WidgetState.selected) ? C.primary : const Color(0xFF6B7595),
          )),
    ),
  );
}
