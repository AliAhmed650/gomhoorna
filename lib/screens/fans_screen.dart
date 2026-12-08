import 'dart:async';

import 'package:flutter/material.dart';

import '../api.dart';
import '../data/fans_repo.dart';
import '../team_names.dart';
import '../theme.dart';
import '../widgets.dart';

class FansScreen extends StatefulWidget {
  final void Function(int) onGoTo;

  /// 0 الكل، 1 ترتيب الجماهير، 2 تحدي الأسبوع، 3 بطاقة المشجع
  final int section;
  const FansScreen({super.key, required this.onGoTo, this.section = 0});

  @override
  State<FansScreen> createState() => _FansScreenState();
}

class _FansScreenState extends State<FansScreen> {
  int _rev = 0;

  bool _show(int s) => widget.section == 0 || widget.section == s;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        const AppHeader(),
        if (_show(1)) ...[
          const SectionTitle('ترتيب الجماهير 🗣️'),
          FutureView<FansData>(
            key: ValueKey('r$_rev'),
            load: FansRepo.load,
            builder: (_, d) => _ranking(d),
          ),
        ],
        if (_show(2)) ...[
          const SectionTitle('تحدي الأسبوع 🏆'),
          WeeklyChallenge(onGoTo: widget.onGoTo),
        ],
        if (_show(3)) ...[
          const SectionTitle('بطاقة المشجع 🎫'),
          FutureView<FansData>(
            key: ValueKey('c$_rev'),
            load: FansRepo.load,
            builder: (_, d) => _card(d),
          ),
        ],
      ],
    );
  }

  Widget _ranking(FansData d) {
    final top = d.rows.take(10).toList();
    final max = top.isEmpty ? 0 : top.first.total;
    return Panel(
      child: Column(children: [
        Row(children: [
          Text('إجمالي المشجعين ${d.totalFans}',
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
          const Spacer(),
          const Text('أصوات الأسبوع ', style: TextStyle(color: C.muted)),
          Text('${d.myWeek}',
              style: const TextStyle(color: C.accent, fontWeight: FontWeight.w900, fontSize: 17)),
        ]),
        const SizedBox(height: 10),
        for (var i = 0; i < top.length; i++) _row(i, top[i], max, d.myTeam),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: d.myTeam == null
              ? OutlinedButton(
                  onPressed: () => widget.onGoTo(3), // الإعدادات
                  child: const Text('اختار فريقك من الإعدادات'),
                )
              : FilledButton.icon(
                  onPressed: () async {
                    await FansRepo.cheer();
                    setState(() => _rev++);
                  },
                  icon: const Icon(Icons.campaign_rounded),
                  label: Text('شجّع ${d.myTeam}',
                      style: const TextStyle(fontWeight: FontWeight.w900)),
                  style: FilledButton.styleFrom(
                    backgroundColor: C.primary,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
        ),
      ]),
    );
  }

  Widget _row(int i, RankRow r, int max, String? mine) {
    final isMine = r.team == mine;
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 3),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: isMine
          ? BoxDecoration(border: Border.all(color: C.accent, width: 1.4), borderRadius: BorderRadius.circular(14))
          : null,
      child: Row(children: [
        SizedBox(width: 22, child: Text('${i + 1}', style: const TextStyle(color: C.muted))),
        CircleAvatar(
          radius: 15,
          backgroundColor: C.border,
          child: Text(r.team.substring(0, 1), style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
        ),
        const SizedBox(width: 8),
        Expanded(
          flex: 4,
          child: Text(r.team,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
        ),
        Expanded(
          flex: 3,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: max == 0 ? 0 : r.total / max,
              minHeight: 8,
              backgroundColor: const Color(0xFF1B3E96),
              color: C.accent,
            ),
          ),
        ),
        SizedBox(
          width: 38,
          child: Text('${r.total}',
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
        ),
        SizedBox(
          width: 34,
          child: Text('${r.week}+',
              textAlign: TextAlign.center,
              style: const TextStyle(color: C.accent, fontWeight: FontWeight.w800)),
        ),
      ]),
    );
  }

  Widget _card(FansData d) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [Color(0xFF2F6BFF), Color(0xFF0B2A80)],
        ),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(children: [
        Row(children: [
          _pill(d.myTeam ?? 'اختار فريقك'),
          const Spacer(),
          _pill('المستوى ${d.level}'),
        ]),
        const SizedBox(height: 16),
        Row(children: [
          CircleAvatar(
            radius: 36,
            backgroundColor: const Color(0x33FFFFFF),
            child: Text(d.name.substring(0, 1),
                style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w900)),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(d.name, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
              Text('مشجع • من ${fmtDay(d.joined)}',
                  style: const TextStyle(color: Color(0xCCFFFFFF))),
              Text('تشجيعاتك: ${d.myTotal}',
                  style: const TextStyle(color: Color(0xCCFFFFFF))),
            ]),
          ),
        ]),
      ]),
    );
  }

  Widget _pill(String t) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: const Color(0x33000000),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0x55FFFFFF)),
        ),
        child: Text(t, style: const TextStyle(fontWeight: FontWeight.w800)),
      );
}

/// تحدي الأسبوع: أقرب ماتش أبطال أوروبا + توقع النتيجة.
class WeeklyChallenge extends StatefulWidget {
  final void Function(int) onGoTo;
  const WeeklyChallenge({super.key, required this.onGoTo});

  @override
  State<WeeklyChallenge> createState() => _WeeklyChallengeState();
}

class _WeeklyChallengeState extends State<WeeklyChallenge> {
  Timer? _t;
  String? _mine;
  Map<String, int> _counts = {'home': 0, 'draw': 0, 'away': 0};

  @override
  void initState() {
    super.initState();
    _t = Timer.periodic(const Duration(seconds: 30), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

  Future<Fixture?> _load() async {
    final f = await Api.nextChampionsLeague();
    if (f != null) {
      _mine = await FansRepo.myPrediction(f.id);
      _counts = await FansRepo.predictionCounts(f.id);
    }
    return f;
  }

  Future<void> _vote(Fixture f, String c) async {
    await FansRepo.predict(f.id, c);
    final cs = await FansRepo.predictionCounts(f.id);
    final mine = await FansRepo.myPrediction(f.id);
    if (!mounted) return;
    setState(() {
      _counts = cs;
      _mine = mine;
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureView<Fixture?>(
      load: _load,
      builder: (_, f) {
        if (f == null) return const EmptyNote('مفيش ماتش جاي في أبطال أوروبا دلوقتي');
        return _body(f);
      },
    );
  }

  Widget _body(Fixture f) {
    final diff = f.time.difference(DateTime.now());
    final locked = diff.isNegative;
    final d = locked ? Duration.zero : diff;
    final home = _counts['home']!, away = _counts['away']!;
    final hasVotes = home + away > 0;
    final homePct = hasVotes ? home / (home + away) : 0.5;
    final homeFlex = (homePct * 100).round().clamp(1, 99);

    Widget box(String n, String label) => Container(
          width: 76,
          margin: const EdgeInsets.symmetric(horizontal: 5),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            border: Border.all(color: C.border),
            borderRadius: BorderRadius.circular(14),
            color: C.card,
          ),
          child: Column(children: [
            Text(n, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
            Text(label, style: const TextStyle(color: C.muted, fontSize: 12)),
          ]),
        );

    Widget team(String logo, String name) => Expanded(
          child: Column(children: [
            TeamLogo(logo, size: 64),
            const SizedBox(height: 6),
            Text(name,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
          ]),
        );

    Widget choice(String key, String label) {
      final picked = _mine == key;
      return Expanded(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: FilledButton(
            onPressed: (locked || _mine != null) ? null : () => _vote(f, key),
            style: FilledButton.styleFrom(
              backgroundColor: picked ? C.primary : C.card,
              disabledBackgroundColor: picked ? C.primary : C.card,
              foregroundColor: Colors.white,
              disabledForegroundColor: picked ? Colors.white : C.muted,
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 4),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: picked ? C.accent : C.border),
              ),
            ),
            child: Text(label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w800)),
          ),
        ),
      );
    }

    return Panel(
      padding: const EdgeInsets.all(18),
      child: Column(children: [
        Text('${f.league} • أقوى ماتش الأسبوع', style: const TextStyle(color: C.muted)),
        const SizedBox(height: 14),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          team(f.homeLogo, arTeam(f.home)),
          const Padding(
            padding: EdgeInsets.only(top: 22),
            child: Text('ضد', style: TextStyle(color: C.muted)),
          ),
          team(f.awayLogo, arTeam(f.away)),
        ]),
        const SizedBox(height: 10),
        Text('${fmtTime(f.time)} • ${fmtShort(f.time)}', style: const TextStyle(color: C.muted, fontSize: 16)),
        const SizedBox(height: 12),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          box('${d.inDays}', 'يوم'),
          box('${d.inHours % 24}', 'ساعة'),
          box('${d.inMinutes % 60}', 'دقيقة'),
        ]),
        const SizedBox(height: 16),
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: SizedBox(
            height: 22,
            child: hasVotes
                ? Row(children: [
                    Expanded(flex: homeFlex, child: Container(color: const Color(0xFF0B57B5))),
                    Expanded(flex: 100 - homeFlex, child: Container(color: const Color(0xFFE6B800))),
                  ])
                : Container(color: C.border),
          ),
        ),
        const SizedBox(height: 4),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(hasVotes ? '${(homePct * 100).round()}%' : '—', style: const TextStyle(fontSize: 12)),
          Text(hasVotes ? '${100 - (homePct * 100).round()}%' : 'كن أول من يتوقع',
              style: const TextStyle(fontSize: 12)),
        ]),
        const SizedBox(height: 12),
        Row(children: [
          const Text('توقعك للماتش', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
          const Spacer(),
          Text(locked ? 'قفل التوقع' : 'يقفل مع صافرة البداية',
              style: const TextStyle(color: C.muted, fontSize: 12)),
        ]),
        const SizedBox(height: 10),
        Row(children: [
          choice('home', 'فوز ${arTeam(f.home)}'),
          choice('draw', 'تعادل'),
          choice('away', 'فوز ${arTeam(f.away)}'),
        ]),
        TextButton(
          onPressed: () => widget.onGoTo(100), // صفحة الماتشات
          child: const Text('كل الماتشات ›',
              style: TextStyle(color: C.accent, fontWeight: FontWeight.w800)),
        ),
      ]),
    );
  }
}
