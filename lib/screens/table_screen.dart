import 'package:flutter/material.dart';

import '../api.dart';
import '../team_names.dart';
import '../theme.dart';
import '../widgets.dart';

class TableScreen extends StatefulWidget {
  /// 0 ترتيب، 1 هدافين، 2 أسيست
  final int initialMode;
  const TableScreen({super.key, this.initialMode = 0});

  @override
  State<TableScreen> createState() => _TableScreenState();
}

class _TableScreenState extends State<TableScreen> {
  String _group = 'eg';
  late League _league = leagues.firstWhere((l) => l.group == _group);
  late int _mode = widget.initialMode; // 0 ترتيب، 1 هدافين، 2 أسيست

  List<League> _inGroup(String g) => leagues.where((l) => l.group == g).toList();

  void _pickGroup(String g) => setState(() {
        _group = g;
        _league = _inGroup(g).first;
      });

  Widget _cat(String label, String g) {
    final selected = _group == g;
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 5),
        child: Panel(
          margin: EdgeInsets.zero,
          selected: selected,
          onTap: () => _pickGroup(g),
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(children: [
            Icon(groupIcon(g), color: selected ? C.accent : C.muted, size: 30),
            const SizedBox(height: 8),
            Text(label, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
            Text('${_inGroup(g).length} مسابقات',
                style: const TextStyle(color: C.muted, fontSize: 12)),
          ]),
        ),
      ),
    );
  }

  Widget _modeBtn(String label, IconData icon, int m) {
    final on = _mode == m;
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 5),
        child: FilledButton.icon(
          onPressed: () => setState(() => _mode = m),
          icon: Icon(icon, size: 20),
          label: Text(label, style: const TextStyle(fontWeight: FontWeight.w800)),
          style: FilledButton.styleFrom(
            backgroundColor: on ? C.primary : C.card,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
              side: BorderSide(color: on ? C.accent : C.border),
            ),
          ),
        ),
      ),
    );
  }

  void _openAll() {
    showModalBottomSheet(
      context: context,
      backgroundColor: C.card,
      builder: (_) => ListView(
        children: [
          for (final l in leagues)
            ListTile(
              leading: Icon(groupIcon(l.group), color: C.accent),
              title: Text(l.name),
              selected: l.id == _league.id,
              onTap: () {
                Navigator.pop(context);
                setState(() {
                  _group = l.group;
                  _league = l;
                });
              },
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        const AppHeader(),
        const SectionTitle('جداول الدوري'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 11),
          child: Row(children: [_cat('مصري', 'eg'), _cat('أفريقي', 'af'), _cat('أوروبي', 'eu')]),
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: 54,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: [
              for (final l in _inGroup(_group))
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 10),
                  child: ChoiceChip(
                    label: Text(l.name, style: const TextStyle(fontWeight: FontWeight.w800)),
                    selected: l.id == _league.id,
                    showCheckmark: false,
                    selectedColor: C.card,
                    backgroundColor: C.bg,
                    side: BorderSide(color: l.id == _league.id ? C.accent : C.border),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                    onSelected: (_) => setState(() => _league = l),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 11),
          child: Row(children: [
            _modeBtn('الترتيب', Icons.format_list_numbered_rounded, 0),
            _modeBtn('الهدافين', Icons.sports_soccer_rounded, 1),
            _modeBtn('الأسيست', Icons.handshake_rounded, 2),
          ]),
        ),
        const SizedBox(height: 10),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: OutlinedButton.icon(
            onPressed: _openAll,
            icon: const Icon(Icons.public_rounded, color: C.accent),
            label: const Text('كل البطولات', style: TextStyle(fontWeight: FontWeight.w800)),
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.white,
              side: const BorderSide(color: C.border),
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
            ),
          ),
        ),
        const SizedBox(height: 12),
        if (_mode == 0)
          FutureView<List<Standing>>(
            key: ValueKey('s${_league.id}'),
            load: () => Api.standings(_league.id),
            builder: (_, rows) => rows.isEmpty
                ? const EmptyNote('مفيش جدول للبطولة دي دلوقتي')
                : _standings(rows),
          )
        else
          FutureView<List<Scorer>>(
            key: ValueKey('p${_league.id}-$_mode'),
            load: () => Api.top(_league.id, assists: _mode == 2),
            builder: (_, rows) => rows.isEmpty
                ? const EmptyNote('مفيش بيانات للبطولة دي دلوقتي')
                : _scorers(rows),
          ),
      ],
    );
  }

  Widget _num(String t, {double w = 30, bool bold = false}) => SizedBox(
        width: w,
        child: Text(t,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 16, fontWeight: bold ? FontWeight.w900 : FontWeight.w600)),
      );

  Widget _standings(List<Standing> rows) {
    const head = TextStyle(color: C.muted, fontWeight: FontWeight.w700);
    Widget h(String t, double w) =>
        SizedBox(width: w, child: Text(t, textAlign: TextAlign.center, style: head));
    return Panel(
      padding: const EdgeInsets.fromLTRB(8, 14, 12, 8),
      child: Column(children: [
        Row(children: [
          const SizedBox(width: 12),
          const SizedBox(width: 26, child: Text('#', style: head)),
          const SizedBox(width: 6),
          const Expanded(child: Text('الفريق', style: head)),
          h('لعب', 34), h('ف', 30), h('ت', 30), h('خ', 30), h('نقاط', 40),
        ]),
        const SizedBox(height: 6),
        for (final r in rows)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(children: [
              Container(
                width: 4,
                height: 40,
                margin: const EdgeInsetsDirectional.only(end: 8),
                decoration: BoxDecoration(
                  color: r.rank <= 4
                      ? const Color(0xFF4CAF7D)
                      : r.rank > rows.length - 3
                          ? C.danger
                          : const Color(0xFF7C8AD6),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
              _num('${r.rank}', w: 26),
              const SizedBox(width: 6),
              TeamLogo(r.logo, size: 26),
              const SizedBox(width: 8),
              Expanded(
                child: Text(arTeam(r.team),
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
              ),
              _num('${r.played}', w: 34),
              _num('${r.win}'),
              _num('${r.draw}'),
              _num('${r.lose}'),
              _num('${r.points}', w: 40, bold: true),
            ]),
          ),
      ]),
    );
  }

  Widget _scorers(List<Scorer> rows) => Panel(
        child: Column(children: [
          for (var i = 0; i < rows.length; i++)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(children: [
                _num('${i + 1}', w: 28),
                ClipOval(child: SizedBox(width: 40, height: 40, child: TeamLogo(rows[i].photo, size: 40))),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(rows[i].name,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
                    Row(children: [
                      TeamLogo(rows[i].logo, size: 16),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(arTeam(rows[i].team),
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: C.muted, fontSize: 12)),
                      ),
                    ]),
                  ]),
                ),
                Text('${rows[i].value}',
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: C.accent)),
              ]),
            ),
        ]),
      );
}
