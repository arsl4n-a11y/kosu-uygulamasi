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
    _anim.forward().whenComplete(() => setState(() => _done = true));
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
          body: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            GestureDetector(
              onTap: _synth.meow,
              child: AnimatedBuilder(
                animation: _anim,
                builder: (_, __) => CustomPaint(size: const Size(192, 192), painter: CatPainter((_anim.value * 16).floor() % 2)),
              ),
            ),
            const SizedBox(height: 24),
            Text(context.t('app'), style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w900, color: Colors.white)),
          ]),
        );
}

