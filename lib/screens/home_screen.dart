import 'package:flutter/material.dart';

import '../theme.dart';
import '../widgets.dart';
import 'fans_screen.dart';
import 'matches_screen.dart';
import 'news_screen.dart';
import 'table_screen.dart';

/// الرئيسية: شبكة مربعات زي تصميم الإعلان.
class HomeScreen extends StatelessWidget {
  final void Function(String title, Widget page) onOpen;
  final void Function(int) onGoTo;
  const HomeScreen({super.key, required this.onOpen, required this.onGoTo});

  @override
  Widget build(BuildContext context) {
    // في الـ RTL أول عنصر في الصف بيبقى على اليمين، زي الصورة.
    final tiles = <List<_Tile>>[
      [
        _Tile('المباريات\nوالنتائج', Icons.sports_soccer_rounded, C.navy,
            () => onOpen('المباريات والنتائج', const MatchesScreen())),
        _Tile('جدول\nالترتيب', Icons.emoji_events_rounded, C.accent,
            () => onOpen('جدول الترتيب', const TableScreen(initialMode: 0))),
      ],
      [
        _Tile('ترتيب\nالجماهير', Icons.groups_rounded, C.primary,
            () => onOpen('ترتيب الجماهير', FansScreen(onGoTo: onGoTo, section: 1))),
        _Tile('الهدافين\nوصناع الأهداف', Icons.bar_chart_rounded, C.primary,
            () => onOpen('الهدافين وصناع الأهداف', const TableScreen(initialMode: 1))),
      ],
      [
        _Tile('بطاقة\nالمشجع', Icons.badge_rounded, C.primary,
            () => onOpen('بطاقة المشجع', FansScreen(onGoTo: onGoTo, section: 3))),
        _Tile('تحدي الأسبوع\nوتوقعات المباريات', Icons.event_available_rounded, C.primary,
            () => onOpen('تحدي الأسبوع', FansScreen(onGoTo: onGoTo, section: 2))),
      ],
    ];

    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        const AppHeader(logoHeight: 190),
        const SizedBox(height: 8),
        for (final row in tiles)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
            child: Row(children: [
              for (var i = 0; i < row.length; i++) ...[
                if (i > 0) const SizedBox(width: 14),
                Expanded(child: _TileView(row[i])),
              ],
            ]),
          ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          child: _TileView(
            _Tile('أخبار كرة القدم', Icons.newspaper_rounded, C.primary,
                () => onOpen('أخبار كرة القدم', const NewsScreen())),
            wide: true,
          ),
        ),
      ],
    );
  }
}

class _Tile {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  _Tile(this.label, this.icon, this.color, this.onTap);
}

class _TileView extends StatelessWidget {
  final _Tile t;
  final bool wide;
  const _TileView(this.t, {this.wide = false});

  @override
  Widget build(BuildContext context) {
    final icon = Icon(t.icon, size: wide ? 34 : 46, color: t.color);
    final text = Text(
      t.label,
      textAlign: TextAlign.center,
      style: const TextStyle(
          color: C.navy, fontSize: 16, fontWeight: FontWeight.w800, height: 1.35),
    );
    return Material(
      color: C.tile,
      elevation: 3,
      shadowColor: const Color(0x66000000),
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: t.onTap,
        child: SizedBox(
          height: wide ? 74 : 132,
          child: Center(
            child: wide
                ? Row(mainAxisSize: MainAxisSize.min, children: [
                    icon,
                    const SizedBox(width: 12),
                    text,
                  ])
                : Column(mainAxisSize: MainAxisSize.min, children: [
                    icon,
                    const SizedBox(height: 10),
                    text,
                  ]),
          ),
        ),
      ),
    );
  }
}
