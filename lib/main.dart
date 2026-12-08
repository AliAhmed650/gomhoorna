import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'data/fans_repo.dart';
import 'screens/home_screen.dart';
import 'screens/matches_screen.dart';
import 'screens/news_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/splash_screen.dart';
import 'screens/table_screen.dart';
import 'theme.dart';
import 'widgets.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await FansRepo.initCloud();
  runApp(const GomhoornaApp());
}

class GomhoornaApp extends StatelessWidget {
  const GomhoornaApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: appName,
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        locale: const Locale('ar'),
        supportedLocales: const [Locale('ar')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: const SplashScreen(),
      );
}

/// أرقام التابات: 0 الرئيسية، 1 المنافسات، 2 الأخبار، 3 الإعدادات.
/// الرقم 100 معناه افتح صفحة الماتشات.
class Shell extends StatefulWidget {
  const Shell({super.key});

  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int _idx = 0;

  void _open(String title, Widget page) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => PageShell(title: title, child: page)),
    );
  }

  void _go(int i) {
    if (i == 100) {
      _open('المباريات والنتائج', const MatchesScreen());
      return;
    }
    Navigator.of(context).popUntil((r) => r.isFirst);
    setState(() => _idx = i);
  }

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      HomeScreen(onOpen: _open, onGoTo: _go),
      const TableScreen(),
      const NewsScreen(),
      SettingsScreen(onSaved: () {}),
    ];
    return Scaffold(
      body: IndexedStack(index: _idx, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _idx,
        onDestinationSelected: _go,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_rounded), label: 'الرئيسية'),
          NavigationDestination(icon: Icon(Icons.emoji_events_rounded), label: 'المنافسات'),
          NavigationDestination(icon: Icon(Icons.newspaper_rounded), label: 'الأخبار'),
          NavigationDestination(icon: Icon(Icons.settings_rounded), label: 'الإعدادات'),
        ],
      ),
    );
  }
}
