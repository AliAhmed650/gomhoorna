import 'package:flutter/material.dart';

import '../api.dart';
import '../theme.dart';
import '../widgets.dart';

class MatchesScreen extends StatefulWidget {
  const MatchesScreen({super.key});

  @override
  State<MatchesScreen> createState() => _MatchesScreenState();
}

class _MatchesScreenState extends State<MatchesScreen> {
  int _offset = 0; // -1 أمس، 0 النهارده، 1 بكرة

  @override
  Widget build(BuildContext context) {
    final day = DateTime.now().add(Duration(days: _offset));
    Widget chip(String label, int off) => Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: ChoiceChip(
              label: SizedBox(width: double.infinity, child: Text(label, textAlign: TextAlign.center)),
              selected: _offset == off,
              selectedColor: C.primary,
              backgroundColor: C.card,
              side: const BorderSide(color: C.border),
              showCheckmark: false,
              onSelected: (_) => setState(() => _offset = off),
            ),
          ),
        );

    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        const AppHeader(),
        const SectionTitle('الماتشات'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(children: [chip('أمس', -1), chip('النهارده', 0), chip('بكرة', 1)]),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 4),
          child: Text(fmtDay(day), style: const TextStyle(color: C.muted)),
        ),
        FutureView<DayFixtures>(
          key: ValueKey(_offset),
          load: () => Api.fixturesByDate(day),
          builder: (_, r) => Column(children: [
            if (r.warning != null)
              Panel(
                child: Row(children: [
                  const Icon(Icons.info_outline_rounded, color: C.accent),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(r.warning!,
                        style: const TextStyle(color: C.muted, fontSize: 12.5, height: 1.5)),
                  ),
                ]),
              ),
            if (r.list.isEmpty)
              const EmptyNote('مفيش ماتشات في اليوم ده')
            else
              for (final f in r.list) FixtureTile(f),
          ]),
        ),
      ],
    );
  }
}
