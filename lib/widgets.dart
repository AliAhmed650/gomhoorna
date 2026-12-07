import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'api.dart';
import 'team_names.dart';
import 'theme.dart';

const appName = 'جمهورنا';
const tagline = 'الكورة المصرية في بيتك وفي كل مكان';

class AppHeader extends StatelessWidget {
  const AppHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(16, MediaQuery.of(context).padding.top + 12, 16, 16),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [C.headerTop, C.bg],
        ),
        border: Border(bottom: BorderSide(color: C.red, width: 2)),
      ),
      child: Stack(
        children: [
          Column(
            children: [
              const Text(appName,
                  style: TextStyle(color: C.red, fontSize: 30, fontWeight: FontWeight.w900)),
              const Text(tagline, style: TextStyle(color: C.muted, fontSize: 13)),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Image.asset('assets/logo.png', width: 58, height: 58),
              ),
            ],
          ),
          PositionedDirectional(
            start: 0,
            top: 6,
            child: IconButton(
              icon: const Icon(Icons.notifications_rounded,
                  color: Color(0xFFFFC107), size: 34),
              onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('التنبيهات جاية قريب')),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  final String text;
  const SectionTitle(this.text, {super.key});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 12),
        child: Text(text, style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w800)),
      );
}

class Panel extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final bool selected;
  final VoidCallback? onTap;
  final EdgeInsets margin;
  const Panel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(14),
    this.selected = false,
    this.onTap,
    this.margin = const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
  });

  @override
  Widget build(BuildContext context) => Padding(
        padding: margin,
        child: Material(
          color: C.card,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(color: selected ? C.red : C.border, width: selected ? 1.6 : 1),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: onTap,
            child: Padding(padding: padding, child: child),
          ),
        ),
      );
}

class TeamLogo extends StatelessWidget {
  final String url;
  final double size;
  const TeamLogo(this.url, {super.key, this.size = 28});

  @override
  Widget build(BuildContext context) {
    final fallback = Icon(Icons.shield_outlined, size: size, color: C.muted);
    if (url.isEmpty) return SizedBox(width: size, height: size, child: fallback);
    return SizedBox(
      width: size,
      height: size,
      child: Image.network(url, fit: BoxFit.contain, errorBuilder: (_, __, ___) => fallback),
    );
  }
}

/// بيحمّل داتا ويعرض تحميل / خطأ مع زرار إعادة محاولة.
/// غيّر الـ key لما تحب تعمل تحميل جديد.
class FutureView<T> extends StatefulWidget {
  final Future<T> Function() load;
  final Widget Function(BuildContext, T) builder;
  const FutureView({super.key, required this.load, required this.builder});

  @override
  State<FutureView<T>> createState() => _FutureViewState<T>();
}

class _FutureViewState<T> extends State<FutureView<T>> {
  late Future<T> _f;

  @override
  void initState() {
    super.initState();
    _f = widget.load();
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<T>(
        future: _f,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Padding(
              padding: EdgeInsets.all(40),
              child: Center(child: CircularProgressIndicator(color: C.red)),
            );
          }
          if (snap.hasError) {
            final msg = snap.error.toString().replaceFirst('Exception: ', '');
            return Panel(
              child: Column(
                children: [
                  const Icon(Icons.wifi_off_rounded, color: C.muted, size: 32),
                  const SizedBox(height: 8),
                  Text(msg, textAlign: TextAlign.center, style: const TextStyle(color: C.muted)),
                  const SizedBox(height: 8),
                  OutlinedButton(
                    onPressed: () => setState(() => _f = widget.load()),
                    child: const Text('حاول تاني'),
                  ),
                ],
              ),
            );
          }
          return widget.builder(context, snap.data as T);
        },
      );
}

class EmptyNote extends StatelessWidget {
  final String text;
  const EmptyNote(this.text, {super.key});

  @override
  Widget build(BuildContext context) => Panel(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 18),
            child: Text(text, style: const TextStyle(color: C.muted)),
          ),
        ),
      );
}

class FixtureTile extends StatelessWidget {
  final Fixture f;
  const FixtureTile(this.f, {super.key});

  @override
  Widget build(BuildContext context) {
    final mid = f.hasScore ? '${f.hg ?? 0} - ${f.ag ?? 0}' : fmtTime(f.time);
    final sub = f.live ? 'مباشر ${f.elapsed ?? ''}′' : (f.finished ? 'انتهت' : fmtShort(f.time));
    Widget side(String logo, String name) => Expanded(
          child: Column(
            children: [
              TeamLogo(logo, size: 40),
              const SizedBox(height: 4),
              Text(name,
                  maxLines: 2,
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
            ],
          ),
        );
    return Panel(
      child: Column(
        children: [
          Text(f.league, style: const TextStyle(color: C.muted, fontSize: 12)),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              side(f.homeLogo, arTeam(f.home)),
              SizedBox(
                width: 92,
                child: Column(
                  children: [
                    Text(mid, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
                    Text(sub,
                        style: TextStyle(
                            fontSize: 12, color: f.live ? C.red : C.muted, fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
              side(f.awayLogo, arTeam(f.away)),
            ],
          ),
        ],
      ),
    );
  }
}

class NewsTile extends StatelessWidget {
  final NewsItem n;
  const NewsTile(this.n, {super.key});

  @override
  Widget build(BuildContext context) {
    final meta = [if (n.source.isNotEmpty) n.source, if (n.date != null) fmtDay(n.date!)].join(' · ');
    return Panel(
      onTap: () async {
        void fail() {
          if (context.mounted) {
            ScaffoldMessenger.of(context)
                .showSnackBar(const SnackBar(content: Text('مقدرتش أفتح الرابط')));
          }
        }

        try {
          final ok = await launchUrl(Uri.parse(n.link), mode: LaunchMode.externalApplication);
          if (!ok) fail();
        } catch (_) {
          fail();
        }
      },
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(n.title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, height: 1.5)),
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(Icons.open_in_new_rounded, size: 16, color: C.muted),
              const SizedBox(width: 6),
              Expanded(child: Text(meta, style: const TextStyle(color: C.muted, fontSize: 13))),
            ],
          ),
        ],
      ),
    );
  }
}
