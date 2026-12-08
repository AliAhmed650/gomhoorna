import 'dart:convert';
import 'dart:io' show HttpDate;

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:xml/xml.dart';

/// مفتاح API-Football (api-sports.io). شغّل التطبيق كده:
/// flutter run --dart-define=API_FOOTBALL_KEY=مفتاحك
const apiKey = String.fromEnvironment('API_FOOTBALL_KEY', defaultValue: '');

/// مفتاح football-data.org (مجاني، الموسم الحالي، الدوريات الأوروبية الكبرى + دوري الأبطال).
/// اختياري. لو متحط بيتستخدم للبطولات اللي ليها كود (fd) تحت، ولو مش متحط كل حاجة بتروح لـ API-Football.
/// flutter run --dart-define=API_FOOTBALL_KEY=... --dart-define=FOOTBALL_DATA_KEY=...
const fdKey = String.fromEnvironment('FOOTBALL_DATA_KEY', defaultValue: '');

/// رابط السيرفر الوسيط (Cloudflare Worker). لو متحط، التطبيق بيكلم الوسيط بدل ما يكلم
/// API-Football و football-data مباشرة، والمفاتيح بتفضل على السيرفر ومش جوه التطبيق.
/// ده كمان اللي بيخلي نسخة الويب تشتغل (المتصفح بيحجب الطلبات المباشرة بسبب CORS).
/// مثال: --dart-define=PROXY_URL=https://gomhoorna-proxy.اسمك.workers.dev
const proxyUrl = String.fromEnvironment('PROXY_URL', defaultValue: '');
bool get _hasProxy => proxyUrl.isNotEmpty;
bool get _hasAf => _hasProxy || apiKey.isNotEmpty;
bool get _hasFd => _hasProxy || fdKey.isNotEmpty;

/// بنزوّد الرقم ده على أرقام ماتشات football-data عشان ما تتخلطش مع أرقام API-Football.
const _fdIdOffset = 10000000;

// ---------------------------------------------------------------- البطولات

class League {
  final int id;
  final String name;
  final String group; // eg | af | eu
  final String? fd; // كود البطولة في football-data.org (لو متاحة هناك مجانًا)
  const League(this.id, this.name, this.group, [this.fd]);

  /// البطولة دي هتتجاب من football-data.org؟
  bool get viaFd => fd != null && _hasFd;
}

League? leagueById(int id) {
  for (final l in leagues) {
    if (l.id == id) return l;
  }
  return null;
}

League? leagueByFd(String code) {
  for (final l in leagues) {
    if (l.fd == code) return l;
  }
  return null;
}

/// أرقام البطولات في API-Football. زوّد أو شيل براحتك.
const leagues = [
  League(233, 'الدوري المصري', 'eg'),
  League(714, 'كأس مصر', 'eg'),
  League(12, 'دوري أبطال أفريقيا', 'af'),
  League(20, 'الكونفيدرالية الأفريقية', 'af'),
  League(6, 'كأس الأمم الأفريقية', 'af'),
  League(39, 'الدوري الإنجليزي', 'eu', 'PL'),
  League(140, 'الدوري الإسباني', 'eu', 'PD'),
  League(135, 'الدوري الإيطالي', 'eu', 'SA'),
  League(78, 'الدوري الألماني', 'eu', 'BL1'),
  League(61, 'الدوري الفرنسي', 'eu', 'FL1'),
  League(2, 'دوري أبطال أوروبا', 'eu', 'CL'),
  League(3, 'الدوري الأوروبي', 'eu'),
];

// ---------------------------------------------------------------- نماذج

class Standing {
  final int rank, played, win, draw, lose, points;
  final String team, logo;
  Standing(this.rank, this.team, this.logo, this.played, this.win, this.draw,
      this.lose, this.points);

  factory Standing.fromJson(dynamic j) => Standing(
        j['rank'] ?? 0,
        j['team']['name'] ?? '',
        j['team']['logo'] ?? '',
        j['all']['played'] ?? 0,
        j['all']['win'] ?? 0,
        j['all']['draw'] ?? 0,
        j['all']['lose'] ?? 0,
        j['points'] ?? 0,
      );

  /// شكل football-data.org
  factory Standing.fromFd(dynamic j) => Standing(
        j['position'] ?? 0,
        j['team']['name'] ?? '',
        j['team']['crest'] ?? '',
        j['playedGames'] ?? 0,
        j['won'] ?? 0,
        j['draw'] ?? 0,
        j['lost'] ?? 0,
        j['points'] ?? 0,
      );
}

class Scorer {
  final String name, team, logo, photo;
  final int value;
  Scorer(this.name, this.team, this.logo, this.photo, this.value);
}

class Fixture {
  final int id, leagueId;
  final String league, home, homeLogo, away, awayLogo, status;
  final int? hg, ag, elapsed;
  final DateTime time;
  Fixture({
    required this.id,
    required this.leagueId,
    required this.league,
    required this.home,
    required this.homeLogo,
    required this.away,
    required this.awayLogo,
    required this.status,
    required this.time,
    this.hg,
    this.ag,
    this.elapsed,
  });

  bool get live => const {'1H', '2H', 'HT', 'ET', 'P', 'BT', 'LIVE'}.contains(status);
  bool get finished => const {'FT', 'AET', 'PEN'}.contains(status);
  bool get hasScore => live || finished;
  bool get postponed => const {'PST', 'CANC', 'SUSP'}.contains(status);

  factory Fixture.fromJson(dynamic j) => Fixture(
        id: j['fixture']['id'],
        time: DateTime.parse(j['fixture']['date']).toLocal(),
        status: j['fixture']['status']['short'] ?? 'NS',
        elapsed: j['fixture']['status']['elapsed'],
        leagueId: j['league']['id'],
        league: j['league']['name'] ?? '',
        home: j['teams']['home']['name'] ?? '',
        homeLogo: j['teams']['home']['logo'] ?? '',
        away: j['teams']['away']['name'] ?? '',
        awayLogo: j['teams']['away']['logo'] ?? '',
        hg: j['goals']['home'],
        ag: j['goals']['away'],
      );

  /// شكل football-data.org
  factory Fixture.fromFd(dynamic j) {
    final code = (j['competition']['code'] as String?) ?? '';
    final lg = leagueByFd(code);
    final st = (j['status'] as String?) ?? '';
    final short = switch (st) {
      'IN_PLAY' => 'LIVE',
      'PAUSED' => 'HT',
      'FINISHED' || 'AWARDED' => 'FT',
      'POSTPONED' => 'PST',
      'CANCELLED' => 'CANC',
      'SUSPENDED' => 'SUSP',
      _ => 'NS',
    };
    final ft = (j['score'] != null ? j['score']['fullTime'] : null) ?? {};
    final minute = j['minute'];
    return Fixture(
      id: _fdIdOffset + (j['id'] as int),
      leagueId: lg?.id ?? 0,
      league: lg?.name ?? ((j['competition']['name'] as String?) ?? ''),
      home: j['homeTeam']['name'] ?? '',
      homeLogo: j['homeTeam']['crest'] ?? '',
      away: j['awayTeam']['name'] ?? '',
      awayLogo: j['awayTeam']['crest'] ?? '',
      status: short,
      time: DateTime.parse(j['utcDate'] as String).toLocal(),
      hg: ft['home'],
      ag: ft['away'],
      elapsed: minute is int ? minute : null,
    );
  }
}

/// ماتشات يوم معين. warning بيتملى لو جزء من المصادر فشل (والباقي نجح).
class DayFixtures {
  final List<Fixture> list;
  final String? warning;
  DayFixtures(this.list, this.warning);
}

class NewsItem {
  final String title, source, link;
  final DateTime? date;
  NewsItem(this.title, this.source, this.link, this.date);
}

// ---------------------------------------------------------------- تنسيق

const months = [
  'يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو',
  'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر'
];

String fmtTime(DateTime d) {
  final h = d.hour % 12 == 0 ? 12 : d.hour % 12;
  final m = d.minute.toString().padLeft(2, '0');
  return '$h:$m ${d.hour >= 12 ? 'م' : 'ص'}';
}

String fmtDay(DateTime d) => '${d.day} ${months[d.month - 1]}';
String fmtShort(DateTime d) => '${d.day}/${d.month}';

// ---------------------------------------------------------------- الـ API

class _Entry {
  final DateTime at;
  final dynamic data;
  _Entry(this.at, this.data);
}

class Api {
  static String get _base => _hasProxy ? '$proxyUrl/af' : 'https://v3.football.api-sports.io';
  static final Map<String, _Entry> _cache = {};

  /// للتجربة على الباقة المجانية: --dart-define=SEASON=2024
  static const _seasonOverride = int.fromEnvironment('SEASON', defaultValue: 0);

  static int get season {
    if (_seasonOverride != 0) return _seasonOverride;
    final n = DateTime.now();
    return n.month >= 7 ? n.year : n.year - 1;
  }

  static Future<List<dynamic>> _get(
    String path,
    Map<String, String> q, {
    Duration ttl = const Duration(minutes: 5),
  }) async {
    if (!_hasAf) {
      throw Exception('مفتاح الـ API مش متحط. شوف ملف README.');
    }
    final uri = Uri.parse('$_base$path').replace(queryParameters: q);
    final key = uri.toString();
    final hit = _cache[key];
    if (hit != null && DateTime.now().difference(hit.at) < ttl) {
      return hit.data as List<dynamic>;
    }
    final res = await http
        .get(uri, headers: _hasProxy ? null : {'x-apisports-key': apiKey})
        .timeout(const Duration(seconds: 15));
    if (res.statusCode != 200) throw Exception('خطأ من السيرفر (${res.statusCode})');
    final body = jsonDecode(utf8.decode(res.bodyBytes));
    final errors = body['errors'];
    if (errors is Map && errors.isNotEmpty) {
      throw Exception(errors.values.first.toString());
    }
    final data = (body['response'] as List?) ?? [];
    _cache[key] = _Entry(DateTime.now(), data);
    return data;
  }

  // ------------------------------------------------ football-data.org

  static String get _fdBase => _hasProxy ? '$proxyUrl/fd' : 'https://api.football-data.org/v4';

  static String _dateStr(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  static String _msg(Object e) => e.toString().replaceFirst('Exception: ', '');

  static Future<Map<String, dynamic>> _fdGet(
    String path, {
    Map<String, String>? q,
    Duration ttl = const Duration(minutes: 5),
  }) async {
    if (!_hasFd) {
      throw Exception('مفتاح football-data مش متحط. شوف README.');
    }
    final uri = Uri.parse('$_fdBase$path').replace(queryParameters: q);
    final key = 'fd:$uri';
    final hit = _cache[key];
    if (hit != null && DateTime.now().difference(hit.at) < ttl) {
      return hit.data as Map<String, dynamic>;
    }
    final res = await http
        .get(uri, headers: _hasProxy ? null : {'X-Auth-Token': fdKey})
        .timeout(const Duration(seconds: 15));
    dynamic body;
    try {
      body = jsonDecode(utf8.decode(res.bodyBytes));
    } catch (_) {}
    if (res.statusCode != 200) {
      final m = body is Map ? (body['message']?.toString() ?? '') : '';
      if (res.statusCode == 429) {
        throw Exception('وصلت للحد الأقصى للطلبات (10 في الدقيقة)، جرّب بعد دقيقة.');
      }
      throw Exception(m.isNotEmpty ? m : 'خطأ من السيرفر (${res.statusCode})');
    }
    final map = body as Map<String, dynamic>;
    _cache[key] = _Entry(DateTime.now(), map);
    return map;
  }

  static Future<List<Standing>> _fdStandings(String code) async {
    final r = await _fdGet('/competitions/$code/standings', ttl: const Duration(minutes: 30));
    final all = (r['standings'] as List?) ?? [];
    if (all.isEmpty) return [];
    final total = all.firstWhere((s) => s['type'] == 'TOTAL', orElse: () => all.first);
    final table = (total['table'] as List?) ?? [];
    return table.map<Standing>(Standing.fromFd).toList();
  }

  /// football-data مفيهوش ترتيب أسيست مستقل: بنجيب أعلى 50 هداف ونرتبهم بالأسيست.
  static Future<List<Scorer>> _fdTop(String code, bool assists) async {
    final r = await _fdGet(
      '/competitions/$code/scorers',
      q: {'limit': '50'},
      ttl: const Duration(minutes: 30),
    );
    final rows = ((r['scorers'] as List?) ?? []).map<Scorer>((j) {
      final p = j['player'] ?? {};
      final t = j['team'] ?? {};
      final v = assists ? j['assists'] : j['goals'];
      return Scorer(
        (p['name'] as String?) ?? '',
        (t['name'] as String?) ?? '',
        (t['crest'] as String?) ?? '',
        '',
        ((v ?? 0) as num).toInt(),
      );
    }).toList();
    if (assists) {
      rows.removeWhere((s) => s.value <= 0);
      rows.sort((a, b) => b.value.compareTo(a.value));
    }
    return rows.take(20).toList();
  }

  static Future<List<Fixture>> _fdFixtures(DateTime d) async {
    // الـ API بيفلتر بتاريخ UTC، فبنطلب يوم قبل ويوم بعد ونفلتر بتوقيتك المحلي.
    final r = await _fdGet(
      '/matches',
      q: {
        'dateFrom': _dateStr(d.subtract(const Duration(days: 1))),
        'dateTo': _dateStr(d.add(const Duration(days: 1))),
      },
      ttl: const Duration(minutes: 1),
    );
    final codes = leagues.where((l) => l.fd != null).map((l) => l.fd!).toSet();
    final out = <Fixture>[];
    for (final m in ((r['matches'] as List?) ?? [])) {
      final code = (m['competition']['code'] as String?) ?? '';
      if (!codes.contains(code)) continue;
      final f = Fixture.fromFd(m);
      if (f.time.year == d.year && f.time.month == d.month && f.time.day == d.day) out.add(f);
    }
    return out;
  }

  static Future<Fixture?> _fdNextCl(String code) async {
    final now = DateTime.now();
    for (var w = 0; w < 3; w++) {
      final r = await _fdGet(
        '/competitions/$code/matches',
        q: {
          'dateFrom': _dateStr(now.add(Duration(days: w * 9))),
          'dateTo': _dateStr(now.add(Duration(days: w * 9 + 9))),
        },
        ttl: const Duration(minutes: 10),
      );
      final list = ((r['matches'] as List?) ?? [])
          .map<Fixture>(Fixture.fromFd)
          .where((f) => !f.finished && !f.postponed)
          .toList();
      if (list.isNotEmpty) {
        list.sort((a, b) => a.time.compareTo(b.time));
        return list.first;
      }
    }
    return null;
  }

  // ------------------------------------------------ واجهة موحدة

  static Future<List<Standing>> standings(int leagueId) async {
    final lg = leagueById(leagueId);
    if (lg != null && lg.viaFd) return _fdStandings(lg.fd!);
    final r = await _get(
      '/standings',
      {'league': '$leagueId', 'season': '$season'},
      ttl: const Duration(minutes: 30),
    );
    if (r.isEmpty) return [];
    final groups = r[0]['league']['standings'] as List;
    if (groups.isEmpty) return [];
    return (groups.first as List).map(Standing.fromJson).toList();
  }

  static Future<List<Scorer>> top(int leagueId, {bool assists = false}) async {
    final lg = leagueById(leagueId);
    if (lg != null && lg.viaFd) return _fdTop(lg.fd!, assists);
    final r = await _get(
      assists ? '/players/topassists' : '/players/topscorers',
      {'league': '$leagueId', 'season': '$season'},
      ttl: const Duration(minutes: 30),
    );
    return r.take(20).map((j) {
      final p = j['player'];
      final s = j['statistics'][0];
      final v = assists ? s['goals']['assists'] : s['goals']['total'];
      return Scorer(p['name'] ?? '', s['team']['name'] ?? '',
          s['team']['logo'] ?? '', p['photo'] ?? '', (v ?? 0) as int);
    }).toList();
  }

  static Future<List<Fixture>> _afFixtures(DateTime d) async {
    final r = await _get(
      '/fixtures',
      {'date': _dateStr(d), 'timezone': 'Africa/Cairo'},
      ttl: const Duration(minutes: 1),
    );
    // البطولات اللي جاية من football-data مش بناخدها من هنا عشان ما تتكررش.
    final ids = leagues.where((l) => !l.viaFd).map((l) => l.id).toSet();
    return r.map(Fixture.fromJson).where((f) => ids.contains(f.leagueId)).toList();
  }

  /// بيجمع المصدرين مع بعض. لو واحد فيهم فشل والتاني نجح بيرجع الناجح مع warning.
  static Future<DayFixtures> fixturesByDate(DateTime d) async {
    final all = <Fixture>[];
    final problems = <String>[];
    var ok = 0;

    Future<void> run(String name, Future<List<Fixture>> Function() f) async {
      try {
        all.addAll(await f());
        ok++;
      } catch (e) {
        problems.add('$name: ${_msg(e)}');
      }
    }

    await Future.wait([
      run('API-Football', () => _afFixtures(d)),
      if (_hasFd) run('football-data', () => _fdFixtures(d)),
    ]);
    if (ok == 0) throw Exception(problems.join('\n'));
    all.sort((a, b) => a.time.compareTo(b.time));
    return DayFixtures(
      all,
      problems.isEmpty ? null : 'جزء من الماتشات مش ظاهر.\n${problems.join('\n')}',
    );
  }

  /// أقرب ماتش في دوري أبطال أوروبا (تحدي الأسبوع).
  static Future<Fixture?> nextChampionsLeague() async {
    final cl = leagueById(2);
    if (cl != null && cl.viaFd) return _fdNextCl(cl.fd!);
    final r = await _get(
      '/fixtures',
      {'league': '2', 'season': '$season', 'next': '1', 'timezone': 'Africa/Cairo'},
      ttl: const Duration(minutes: 10),
    );
    if (r.isEmpty) return null;
    return Fixture.fromJson(r.first);
  }

  /// الأخبار من RSS (مفيش مفتاح مطلوب).
  static Future<List<NewsItem>> news() async {
    final q = Uri.encodeComponent('الدوري المصري الأهلي الزمالك');
    // على الويب المتصفح بيحجب Google News (CORS)، فبنعدّيه من الوسيط لو متحط.
    final uri = _hasProxy
        ? Uri.parse('$proxyUrl/news?q=$q')
        : Uri.parse('https://news.google.com/rss/search?q=$q&hl=ar&gl=EG&ceid=EG:ar');
    final res = await http.get(uri).timeout(const Duration(seconds: 15));
    if (res.statusCode != 200) {
      throw Exception('مقدرتش أجيب الأخبار (${res.statusCode}) ${utf8.decode(res.bodyBytes, allowMalformed: true)}');
    }
    final doc = XmlDocument.parse(utf8.decode(res.bodyBytes));
    return doc.findAllElements('item').take(30).map((e) {
      var title = e.getElement('title')?.innerText ?? '';
      final source = e.getElement('source')?.innerText ?? '';
      if (source.isNotEmpty && title.endsWith(' - $source')) {
        title = title.substring(0, title.length - source.length - 3);
      }
      DateTime? date;
      try {
        date = HttpDate.parse(e.getElement('pubDate')?.innerText ?? '').toLocal();
      } catch (_) {}
      return NewsItem(title, source, e.getElement('link')?.innerText ?? '', date);
    }).toList();
  }
}

IconData groupIcon(String g) => switch (g) {
      'eg' => Icons.flag_rounded,
      'af' => Icons.public_rounded,
      _ => Icons.sports_soccer_rounded,
    };
