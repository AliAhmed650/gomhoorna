import 'dart:convert';
import 'dart:io' show HttpDate;

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:xml/xml.dart';

/// مفتاح API-Football (api-sports.io). شغّل التطبيق كده:
/// flutter run --dart-define=API_FOOTBALL_KEY=مفتاحك
const apiKey = String.fromEnvironment('API_FOOTBALL_KEY', defaultValue: '');

// ---------------------------------------------------------------- البطولات

class League {
  final int id;
  final String name;
  final String group; // eg | af | eu
  const League(this.id, this.name, this.group);
}

/// أرقام البطولات في API-Football. زوّد أو شيل براحتك.
const leagues = [
  League(233, 'الدوري المصري', 'eg'),
  League(714, 'كأس مصر', 'eg'),
  League(12, 'دوري أبطال أفريقيا', 'af'),
  League(20, 'الكونفيدرالية الأفريقية', 'af'),
  League(6, 'كأس الأمم الأفريقية', 'af'),
  League(39, 'الدوري الإنجليزي', 'eu'),
  League(140, 'الدوري الإسباني', 'eu'),
  League(135, 'الدوري الإيطالي', 'eu'),
  League(78, 'الدوري الألماني', 'eu'),
  League(61, 'الدوري الفرنسي', 'eu'),
  League(2, 'دوري أبطال أوروبا', 'eu'),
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
  final List<dynamic> data;
  _Entry(this.at, this.data);
}

class Api {
  static const _base = 'https://v3.football.api-sports.io';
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
    if (apiKey.isEmpty) {
      throw Exception('مفتاح الـ API مش متحط. شوف ملف README.');
    }
    final uri = Uri.parse('$_base$path').replace(queryParameters: q);
    final key = uri.toString();
    final hit = _cache[key];
    if (hit != null && DateTime.now().difference(hit.at) < ttl) return hit.data;
    final res = await http
        .get(uri, headers: {'x-apisports-key': apiKey})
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

  static Future<List<Standing>> standings(int leagueId) async {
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

  static Future<List<Fixture>> fixturesByDate(DateTime d) async {
    final ds =
        '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
    final r = await _get(
      '/fixtures',
      {'date': ds, 'timezone': 'Africa/Cairo'},
      ttl: const Duration(minutes: 1),
    );
    final ids = leagues.map((l) => l.id).toSet();
    final list = r.map(Fixture.fromJson).where((f) => ids.contains(f.leagueId)).toList();
    list.sort((a, b) => a.time.compareTo(b.time));
    return list;
  }

  /// أقرب ماتش في دوري أبطال أوروبا (تحدي الأسبوع).
  static Future<Fixture?> nextChampionsLeague() async {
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
    final uri = Uri.parse(
        'https://news.google.com/rss/search?q=$q&hl=ar&gl=EG&ceid=EG:ar');
    final res = await http.get(uri).timeout(const Duration(seconds: 15));
    if (res.statusCode != 200) throw Exception('مقدرتش أجيب الأخبار (${res.statusCode})');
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
