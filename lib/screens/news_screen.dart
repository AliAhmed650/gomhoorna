import 'package:flutter/material.dart';

import '../api.dart';
import '../widgets.dart';

class NewsScreen extends StatelessWidget {
  const NewsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        const AppHeader(),
        const SectionTitle('آخر الأخبار 📰'),
        FutureView<List<NewsItem>>(
          load: Api.news,
          builder: (_, list) {
            if (list.isEmpty) return const EmptyNote('مفيش أخبار دلوقتي');
            return Column(children: [for (final n in list) NewsTile(n)]);
          },
        ),
      ],
    );
  }
}
