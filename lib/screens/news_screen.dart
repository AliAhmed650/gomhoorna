import 'dart:async';

import 'package:flutter/material.dart';

import '../api.dart';
import '../theme.dart';
import '../widgets.dart';

/// الأخبار بتتحدث لوحدها كل دقيقتين وانت فاتح الشاشة، وكمان لما ترجع للتطبيق،
/// وتقدر تسحب لتحت للتحديث الفوري. (مفيش إشعارات push، التحديث بيحصل والتطبيق مفتوح.)
class NewsScreen extends StatefulWidget {
  const NewsScreen({super.key});

  @override
  State<NewsScreen> createState() => _NewsScreenState();
}

class _NewsScreenState extends State<NewsScreen> with WidgetsBindingObserver {
  static const _every = Duration(minutes: 2);

  List<NewsItem>? _items;
  Object? _error;
  DateTime? _updated;
  bool _loading = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _refresh();
    _timer = Timer.periodic(_every, (_) => _refresh());
  }

  @override
  void dispose() {
    _timer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _refresh();
  }

  Future<void> _refresh() async {
    if (_loading) return;
    setState(() => _loading = true);
    try {
      final list = await Api.news();
      if (!mounted) return;
      setState(() {
        _items = list;
        _error = null;
        _updated = DateTime.now();
      });
    } catch (e) {
      if (!mounted) return;
      // لو عندنا أخبار قديمة بنسيبها ظاهرة ومنبوّظش الشاشة بسبب فشل تحديث واحد.
      if (_items == null) setState(() => _error = e);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final items = _items;
    return RefreshIndicator(
      onRefresh: _refresh,
      color: C.accent,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          const AppHeader(),
          const SectionTitle('آخر الأخبار 📰'),
          if (_updated != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Text(
                'اتحدّث ${fmtTime(_updated!)} · بيتحدث تلقائي',
                style: const TextStyle(color: C.muted, fontSize: 12),
              ),
            ),
          if (items == null && _error == null)
            const Padding(
              padding: EdgeInsets.all(40),
              child: Center(child: CircularProgressIndicator(color: C.accent)),
            )
          else if (items == null)
            Panel(
              child: Column(children: [
                const Icon(Icons.wifi_off_rounded, color: C.muted, size: 32),
                const SizedBox(height: 8),
                Text(
                  _error.toString().replaceFirst('Exception: ', ''),
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: C.muted),
                ),
                const SizedBox(height: 8),
                OutlinedButton(onPressed: _refresh, child: const Text('حاول تاني')),
              ]),
            )
          else if (items.isEmpty)
            const EmptyNote('مفيش أخبار دلوقتي')
          else
            for (final n in items) NewsTile(n),
        ],
      ),
    );
  }
}
