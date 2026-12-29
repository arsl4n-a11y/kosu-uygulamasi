import 'dart:math';
import 'package:flutter/material.dart';
import '../core/audio/sound_synth.dart';
import 'cat.dart';
import '../core/l10n/strings.dart';
import '../core/theme/app_theme.dart';

class Splash extends StatefulWidget {
  const Splash({super.key, required this.child});
  final Widget child;
  @override
  State<Splash> createState() => _SplashState();
}

class _SplashState extends State<Splash> with SingleTickerProviderStateMixin {
  late final _anim = AnimationController(vsync: this, duration: const Duration(milliseconds: 2500));
  bool _done = false;
  final _synth = SoundSynth();

  @override
  void initState() {
    super.initState();
    _anim.forward().whenComplete(() {
      if (mounted) setState(() => _done = true);
    });
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _done
      ? widget.child
      : Scaffold(
          backgroundColor: navy,
          body: SizedBox.expand(
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              GestureDetector(
                onTap: _synth.meow,
                child: AnimatedBuilder(
                  animation: _anim,
                  builder: (_, __) {
                    final jump = sin(_anim.value * pi * 4).abs();
                    return CustomPaint(
                      size: const Size(280, 280),
                      painter: _WavePainter(_anim.value),
                      child: SizedBox.square(
                        dimension: 280,
                        child: Center(
                          child: Transform.translate(
                            offset: Offset(0, -36 * jump),
                            child: CustomPaint(size: const Size.square(168), painter: CatPainter((_anim.value * 16).floor() % 2)),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),
              Text(context.t('app'), textAlign: TextAlign.center, style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w900, color: Colors.white)),
              const SizedBox(height: 6),
              Text(context.t('slogan'), style: const TextStyle(fontSize: 16, letterSpacing: 1.5, color: Colors.white70)),
            ]),
          ),
        );
}

/// Expanding rings with twinkling dots around the cat.
class _WavePainter extends CustomPainter {
  _WavePainter(this.t);
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    for (var i = 0; i < 3; i++) {
      final p = (t * 2 + i / 3) % 1;
      canvas.drawCircle(c, 60 + 90 * p, Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = Colors.amber.withOpacity(0.6 * (1 - p)));
    }
    for (var i = 0; i < 10; i++) {
      final a = i * pi / 5 + t;
      final glow = sin(t * 12 + i).abs();
      canvas.drawCircle(c + Offset(cos(a), sin(a)) * (i.isEven ? 120.0 : 138.0), 1.5 + 3 * glow,
          Paint()..color = Colors.white.withOpacity(0.3 + 0.7 * glow));
    }
  }

  @override
  bool shouldRepaint(_WavePainter old) => old.t != t;
}
