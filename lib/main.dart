import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'data/fans_repo.dart';
import 'screens/fans_screen.dart';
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

class Shell extends StatefulWidget {
  const Shell({super.key});

  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int _idx = 0;
  int _rev = 0; // بيزيد لما الإعدادات تتغير عشان الجماهير تتحدث

  void _go(int i) => setState(() => _idx = i);

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      HomeScreen(onGoTo: _go),
      const MatchesScreen(),
      const TableScreen(),
      FansScreen(key: ValueKey('fans$_rev'), onGoTo: _go),
      const NewsScreen(),
      SettingsScreen(onSaved: () => setState(() => _rev++)),
    ];
    return Scaffold(
      body: IndexedStack(index: _idx, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _idx,
        onDestinationSelected: _go,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_rounded), label: 'الرئيسية'),
          NavigationDestination(icon: Icon(Icons.sports_soccer_rounded), label: 'الماتشات'),
          NavigationDestination(icon: Icon(Icons.bar_chart_rounded), label: 'الجدول'),
          NavigationDestination(icon: Icon(Icons.groups_rounded), label: 'الجماهير'),
          NavigationDestination(icon: Icon(Icons.newspaper_rounded), label: 'الأخبار'),
          NavigationDestination(icon: Icon(Icons.settings_rounded), label: 'الإعدادات'),
        ],
      ),
    );
  }
}
