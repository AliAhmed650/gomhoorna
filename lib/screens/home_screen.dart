import 'package:flutter/material.dart';

import '../api.dart';
import '../theme.dart';
import '../widgets.dart';

class HomeScreen extends StatelessWidget {
  final void Function(int) onGoTo;
  const HomeScreen({super.key, required this.onGoTo});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        const AppHeader(),
        const SectionTitle('ماتشات النهارده ⚽'),
        FutureView<List<Fixture>>(
          load: () => Api.fixturesByDate(DateTime.now()),
          builder: (_, list) {
            if (list.isEmpty) return const EmptyNote('مفيش ماتشات النهارده في البطولات دي');
            final sorted = [...list]..sort((a, b) => (b.live ? 1 : 0).compareTo(a.live ? 1 : 0));
            return Column(children: [
              for (final f in sorted.take(5)) FixtureTile(f),
              TextButton(
                onPressed: () => onGoTo(1),
                child: const Text('كل الماتشات ›',
                    style: TextStyle(color: C.red, fontWeight: FontWeight.w800)),
              ),
            ]);
          },
        ),
        const SectionTitle('آخر الأخبار 📰'),
        FutureView<List<NewsItem>>(
          load: Api.news,
          builder: (_, list) => Column(children: [
            for (final n in list.take(4)) NewsTile(n),
            TextButton(
              onPressed: () => onGoTo(4),
              child: const Text('كل الأخبار ›',
                  style: TextStyle(color: C.red, fontWeight: FontWeight.w800)),
            ),
          ]),
        ),
      ],
    );
  }
}
