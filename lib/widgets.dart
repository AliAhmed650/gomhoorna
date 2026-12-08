import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:url_launcher/url_launcher.dart';

import 'api.dart';
import 'team_names.dart';
import 'theme.dart';

const appName = 'جمهورنا';
const tagline = 'الكورة المصرية في بيتك وفي كل مكان';

/// لو true الـ AppHeader بيختفي (للصفحات اللي بتتفتح من الرئيسية وليها شريط عنوان).
class HeaderScope extends InheritedWidget {
  final bool hide;
  const HeaderScope({super.key, required this.hide, required super.child});

  static bool hidden(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<HeaderScope>()?.hide ?? false;

  @override
  bool updateShouldNotify(HeaderScope old) => old.hide != hide;
}

/// صفحة بتتفتح فوق الرئيسية: شريط عنوان + زرار رجوع.
class PageShell extends StatelessWidget {
  final String title;
  final Widget child;
  const PageShell({super.key, required this.title, required this.child});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(title)),
        body: HeaderScope(hide: true, child: child),
      );
}

class AppHeader extends StatelessWidget {
  final double logoHeight;
  const AppHeader({super.key, this.logoHeight = 120});

  @override
  Widget build(BuildContext context) {
    if (HeaderScope.hidden(context)) return const SizedBox(height: 4);
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(16, MediaQuery.of(context).padding.top + 8, 16, 10),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [C.headerTop, C.bg],
        ),
      ),
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          const Positioned.fill(child: CustomPaint(painter: StadiumLights())),
          Column(
            children: [
              Image.asset('assets/logo_banner.png', height: logoHeight, fit: BoxFit.contain),
              const SizedBox(height: 2),
              const Text(tagline, style: TextStyle(color: C.muted, fontSize: 13)),
            ],
          ),
        ],
      ),
    );
  }
}

/// أضواء الاستاد (دوائر ناعمة) في خلفية الهيدر.
class StadiumLights extends CustomPainter {
  const StadiumLights();

  @override
  void paint(Canvas canvas, Size size) {
    void glow(Offset c, double r, double a) {
      final p = Paint()
        ..shader = RadialGradient(colors: [
          Color.fromRGBO(190, 215, 255, a),
          const Color.fromRGBO(190, 215, 255, 0),
        ]).createShader(Rect.fromCircle(center: c, radius: r));
      canvas.drawCircle(c, r, p);
    }

    glow(Offset(size.width * 0.04, size.height * 0.08), size.width * 0.28, 0.55);
    glow(Offset(size.width * 0.97, size.height * 0.1), size.width * 0.3, 0.5);
    glow(Offset(size.width * 0.5, size.height * 0.0), size.width * 0.35, 0.25);
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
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
            side: BorderSide(color: selected ? C.accent : C.border, width: selected ? 1.6 : 1),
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
      child: url.toLowerCase().split('?').first.endsWith('.svg')
          ? SvgPicture.network(url, fit: BoxFit.contain, placeholderBuilder: (_) => fallback)
          : Image.network(url, fit: BoxFit.contain, errorBuilder: (_, __, ___) => fallback),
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
              child: Center(child: CircularProgressIndicator(color: C.accent)),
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
    final sub = f.live
        ? (f.elapsed != null ? 'مباشر ${f.elapsed}′' : 'مباشر')
        : (f.finished ? 'انتهت' : (f.postponed ? 'مؤجلة' : fmtShort(f.time)));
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
                            fontSize: 12, color: f.live ? C.danger : C.muted, fontWeight: FontWeight.w700)),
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
