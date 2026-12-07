import 'dart:async';

import 'package:flutter/material.dart';

import '../main.dart';
import '../widgets.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _pulse =
      AnimationController(vsync: this, duration: const Duration(seconds: 2))..repeat(reverse: true);
  Timer? _timer;
  bool _gone = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(seconds: 5), _next);
  }

  void _next() {
    if (_gone || !mounted) return;
    _gone = true;
    Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const Shell()));
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF0B1A2B), Color(0xFF10263D)],
          ),
        ),
        child: Stack(
          children: [
            Positioned.fill(child: CustomPaint(painter: _BeamPainter())),
            Positioned(left: 0, right: 0, bottom: 0, height: 320, child: CustomPaint(painter: _CrowdPainter())),
            SafeArea(
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedBuilder(
                      animation: _pulse,
                      builder: (_, child) => Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(40),
                          boxShadow: [
                            BoxShadow(
                              color: Color.fromRGBO(255, 170, 40, 0.15 + 0.25 * _pulse.value),
                              blurRadius: 40 + 30 * _pulse.value,
                              spreadRadius: 6,
                            ),
                          ],
                        ),
                        child: child,
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(40),
                        child: Image.asset('assets/logo.png', width: 220, height: 220),
                      ),
                    ),
                    const SizedBox(height: 36),
                    const Text(appName,
                        style: TextStyle(fontSize: 44, fontWeight: FontWeight.w900, color: Colors.white)),
                    const SizedBox(height: 10),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 36),
                      child: Text(
                        '$tagline.. انت موجود فيه',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 18, color: Color(0xFFE5B544), fontWeight: FontWeight.w700, height: 1.6),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 40,
              child: Center(
                child: OutlinedButton.icon(
                  onPressed: _next,
                  icon: const Icon(Icons.skip_next_rounded),
                  label: const Text('تخطي', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: const BorderSide(color: Colors.white24),
                    backgroundColor: const Color(0x55000000),
                    padding: const EdgeInsets.symmetric(horizontal: 52, vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BeamPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color.fromRGBO(255, 255, 255, 0.12), Color.fromRGBO(255, 255, 255, 0)],
      ).createShader(Offset.zero & size);
    for (final left in [true, false]) {
      final path = Path()
        ..moveTo(left ? 0 : size.width, 0)
        ..lineTo(left ? size.width * 0.14 : size.width * 0.86, 0)
        ..lineTo(size.width * 0.5, size.height * 0.45)
        ..close();
      canvas.drawPath(path, p);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

class _CrowdPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = const Color(0xFF1B3A5C);
    for (var row = 0; row < 3; row++) {
      final y = row * 90.0 + 30;
      final offset = row.isEven ? 0.0 : 22.0;
      for (var x = -20.0 + offset; x < size.width + 40; x += 46) {
        canvas.drawCircle(Offset(x, y), 14, paint);
        canvas.drawRRect(
          RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(x, y + 40), width: 34, height: 52), const Radius.circular(14)),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}
