import 'dart:math';
import 'package:flutter/material.dart';
import '../../core/data/store.dart';
import '../../core/l10n/strings.dart';
import '../studio/studio_screen.dart';
import 'milestones.dart';

Future<void> celebrate(BuildContext context, Store store, Achievement a, int more) {
  final lang = Localizations.localeOf(context).languageCode;
  final color = Theme.of(context).colorScheme.primary;
  return showDialog<void>(
    context: context,
    builder: (c) => Stack(children: [
      Center(
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: const Duration(milliseconds: 900),
          curve: Curves.easeOutBack,
          builder: (_, v, child) => Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.001)
              ..rotateY((1 - v) * pi),
            child: Transform.scale(scale: 0.4 + 0.6 * v, child: child),
          ),
          child: AlertDialog(
            content: Column(mainAxisSize: MainAxisSize.min, children: [
              Container(
                padding: const EdgeInsets.all(30),
                decoration: BoxDecoration(gradient: RadialGradient(colors: [color.withOpacity(0.7), color.withOpacity(0)])),
                child: Text(a.emoji, style: const TextStyle(fontSize: 76)),
              ),
              Text(a.title(lang), textAlign: TextAlign.center, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
              Text(a.rule(lang), textAlign: TextAlign.center),
              if (more > 0) Text('+$more 🏅'),
            ]),
            actions: [
              TextButton(onPressed: () => Navigator.pop(c), child: Text(MaterialLocalizations.of(c).okButtonLabel)),
              FilledButton(
                onPressed: () {
                  final run = store.runs.isNotEmpty && DateTime.now().difference(store.runs.first.date).inMinutes < 2
                      ? store.runs.first
                      : null;
                  Navigator.pop(c);
                  Navigator.push(context, MaterialPageRoute<void>(builder: (_) => StudioScreen(store, run: run)));
                },
                child: Text(context.t('share')),
              ),
            ],
          ),
        ),
      ),
      const Positioned.fill(child: IgnorePointer(child: Confetti())),
    ]),
  );
}

class Confetti extends StatelessWidget {
  const Confetti({super.key});

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(seconds: 3),
        builder: (_, t, __) => CustomPaint(painter: _ConfettiPainter(t)),
      );
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter(this.t);
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    if (t >= 1) return;
    final random = Random(7);
    for (var i = 0; i < 120; i++) {
      final x = random.nextDouble() * size.width + sin(t * 12 + i) * 12;
      final y = -random.nextDouble() * size.height * 0.6 + t * size.height * 1.6;
      final paint = Paint()..color = Colors.primaries[i % Colors.primaries.length];
      if (i % 5 == 0) {
        // twinkling star
        final r = 4 + 4 * sin(t * 30 + i).abs();
        final center = Offset(random.nextDouble() * size.width, random.nextDouble() * size.height);
        paint.strokeWidth = 2;
        canvas.drawLine(center - Offset(r, 0), center + Offset(r, 0), paint);
        canvas.drawLine(center - Offset(0, r), center + Offset(0, r), paint);
      } else {
        canvas.drawRect(Rect.fromLTWH(x, y, 7, 11), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter old) => old.t != t;
}
