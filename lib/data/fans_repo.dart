import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../firebase_options.dart';

/// بيانات الجماهير: لو Firebase متظبط بتتخزن أونلاين ومشتركة بين كل المستخدمين،
/// ولو مش متظبط (أو فشل التهيئة) التطبيق بيشتغل محلي على الموبايل بس.

class RankRow {
  final String team;
  final int total, week;
  RankRow(this.team, this.total, this.week);
}

class FansData {
  final String? myTeam;
  final String name;
  final int myTotal, myWeek;
  final DateTime joined;
  final List<RankRow> rows;
  FansData(this.myTeam, this.name, this.myTotal, this.myWeek, this.joined, this.rows);

  int get totalFans => rows.fold(0, (s, r) => s + r.total);
  int get level => 1 + myTotal ~/ 10;
}

class FansRepo {
  static const teams = [
    'الأهلي', 'الزمالك', 'بيراميدز', 'الإسماعيلي', 'الاتحاد السكندري',
    'الجونة', 'المصري', 'ديروط', 'أبو قير للأسمدة', 'إنبي',
    'الإنتاج الحربي', 'سيراميكا كليوباترا', 'بتروجت', 'زد',
    'مودرن سبورت', 'المقاولون العرب',
  ];

  /// true لو Firebase اشتغل. بيتظبط في [initCloud].
  static bool useFirebase = false;

  /// بتتنادي مرة واحدة في main(). لو فشلت بنكمل محلي.
  static Future<void> initCloud() async {
    try {
      await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
      if (FirebaseAuth.instance.currentUser == null) {
        await FirebaseAuth.instance.signInAnonymously();
      }
      useFirebase = true;
    } catch (_) {
      useFirebase = false;
    }
  }

  static String _weekKey() {
    final n = DateTime.now();
    final monday = n.subtract(Duration(days: n.weekday - 1));
    return '${monday.year}-${monday.month}-${monday.day}';
  }

  static int _int(Object? v) => (v as num?)?.toInt() ?? 0;

  // ------------------------------------------------------------ واجهة عامة

  static Future<FansData> load() => useFirebase ? _loadCloud() : _loadLocal();

  static Future<void> saveProfile(String name, String? team) =>
      useFirebase ? _saveProfileCloud(name, team) : _saveProfileLocal(name, team);

  static Future<void> cheer() => useFirebase ? _cheerCloud() : _cheerLocal();

  /// choice = home | draw | away
  static Future<String?> myPrediction(int id) =>
      useFirebase ? _myPredictionCloud(id) : _myPredictionLocal(id);

  static Future<Map<String, int>> predictionCounts(int id) =>
      useFirebase ? _countsCloud(id) : _countsLocal(id);

  static Future<void> predict(int id, String choice) =>
      useFirebase ? _predictCloud(id, choice) : _predictLocal(id, choice);

  static String _cleanName(String n) => n.trim().isEmpty ? 'مشجع جمهورنا' : n.trim();

  static List<RankRow> _sorted(List<RankRow> rows) {
    rows.sort((a, b) => b.total != a.total
        ? b.total.compareTo(a.total)
        : teams.indexOf(a.team).compareTo(teams.indexOf(b.team)));
    return rows;
  }

  // ------------------------------------------------------------ Firebase

  static FirebaseFirestore get _db => FirebaseFirestore.instance;
  static String get _uid => FirebaseAuth.instance.currentUser!.uid;

  static Future<FansData> _loadCloud() async {
    final wk = _weekKey();
    final meRef = _db.collection('users').doc(_uid);
    var meSnap = await meRef.get();
    if (!meSnap.exists) {
      await meRef.set({'name': 'مشجع جمهورنا', 'joined': Timestamp.now(), 'total': 0});
      meSnap = await meRef.get();
    }
    final me = meSnap.data() ?? {};
    final teamSnap = await _db.collection('teams').get();
    final byTeam = {for (final d in teamSnap.docs) d.id: d.data()};
    final rows = _sorted(teams.map((t) {
      final m = byTeam[t];
      return RankRow(t, _int(m?['total']), _int(m?['w_$wk']));
    }).toList());
    final joined = me['joined'];
    return FansData(
      me['team'] as String?,
      (me['name'] as String?) ?? 'مشجع جمهورنا',
      _int(me['total']),
      _int(me['w_$wk']),
      joined is Timestamp ? joined.toDate() : DateTime.now(),
      rows,
    );
  }

  static Future<void> _saveProfileCloud(String name, String? team) async {
    await _db.collection('users').doc(_uid).set({
      'name': _cleanName(name),
      if (team != null) 'team': team,
    }, SetOptions(merge: true));
  }

  static Future<void> _cheerCloud() async {
    final meRef = _db.collection('users').doc(_uid);
    final team = (await meRef.get()).data()?['team'] as String?;
    if (team == null) return;
    final wk = _weekKey();
    final batch = _db.batch();
    batch.set(meRef, {'total': FieldValue.increment(1), 'w_$wk': FieldValue.increment(1)},
        SetOptions(merge: true));
    batch.set(_db.collection('teams').doc(team),
        {'total': FieldValue.increment(1), 'w_$wk': FieldValue.increment(1)},
        SetOptions(merge: true));
    await batch.commit();
  }

  static Future<String?> _myPredictionCloud(int id) async {
    final s = await _db.collection('users').doc(_uid).collection('predictions').doc('$id').get();
    return s.data()?['choice'] as String?;
  }

  static Future<Map<String, int>> _countsCloud(int id) async {
    final m = (await _db.collection('fixtures').doc('$id').get()).data();
    return {for (final c in const ['home', 'draw', 'away']) c: _int(m?[c])};
  }

  static Future<void> _predictCloud(int id, String choice) async {
    final mine = _db.collection('users').doc(_uid).collection('predictions').doc('$id');
    if ((await mine.get()).exists) return;
    final batch = _db.batch();
    batch.set(mine, {'choice': choice, 'at': Timestamp.now()});
    batch.set(_db.collection('fixtures').doc('$id'),
        {choice: FieldValue.increment(1)}, SetOptions(merge: true));
    await batch.commit();
  }

  // ------------------------------------------------------------ محلي

  static Future<SharedPreferences> get _p => SharedPreferences.getInstance();

  static Future<FansData> _loadLocal() async {
    final p = await _p;
    final wk = _weekKey();
    final rows = _sorted(teams
        .map((t) => RankRow(t, p.getInt('tc_$t') ?? 0, p.getInt('tw_${wk}_$t') ?? 0))
        .toList());
    var joined = DateTime.tryParse(p.getString('joined') ?? '');
    if (joined == null) {
      joined = DateTime.now();
      await p.setString('joined', joined.toIso8601String());
    }
    return FansData(
      p.getString('team'),
      p.getString('name') ?? 'مشجع جمهورنا',
      p.getInt('my_total') ?? 0,
      p.getInt('mw_$wk') ?? 0,
      joined,
      rows,
    );
  }

  static Future<void> _saveProfileLocal(String name, String? team) async {
    final p = await _p;
    await p.setString('name', _cleanName(name));
    if (team != null) await p.setString('team', team);
  }

  static Future<void> _cheerLocal() async {
    final p = await _p;
    final team = p.getString('team');
    if (team == null) return;
    final wk = _weekKey();
    Future<void> inc(String k) async => p.setInt(k, (p.getInt(k) ?? 0) + 1);
    await inc('tc_$team');
    await inc('tw_${wk}_$team');
    await inc('my_total');
    await inc('mw_$wk');
  }

  static Future<String?> _myPredictionLocal(int id) async => (await _p).getString('pred_$id');

  static Future<Map<String, int>> _countsLocal(int id) async {
    final p = await _p;
    return {for (final c in const ['home', 'draw', 'away']) c: p.getInt('pc_${id}_$c') ?? 0};
  }

  static Future<void> _predictLocal(int id, String choice) async {
    final p = await _p;
    if (p.getString('pred_$id') != null) return;
    await p.setString('pred_$id', choice);
    final k = 'pc_${id}_$choice';
    await p.setInt(k, (p.getInt(k) ?? 0) + 1);
  }
}
