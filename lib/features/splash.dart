import 'package:flutter/material.dart';
import '../core/l10n/strings.dart';
import '../core/theme/app_theme.dart';

const _body = ['.........#...#..', '.........#####..', '#........#o#o#..', '#........#####..',
  '.#..########....', '..##########....', '...#########....'];
const _legs = [['..##.....##.....', '.#.........#....'], ['....#...#.......', '....#...#.......']];

class Splash extends StatefulWidget {
  const Splash({super.key, required this.child});
  final Widget child;
  @override
  State<Splash> createState() => _SplashState();
}

class _SplashState extends State<Splash> with SingleTickerProviderStateMixin {
  late final _anim = AnimationController(vsync: this, duration: const Duration(milliseconds: 1800));
  bool _done = false;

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
            AnimatedBuilder(
              animation: _anim,
              builder: (_, __) => CustomPaint(size: const Size(double.infinity, 100), painter: _Cat(_anim.value, Theme.of(context).colorScheme.primary)),
            ),
            const SizedBox(height: 24),
            Text(context.t('app'), style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w900, color: Colors.white)),
          ]),
        );
}

class _Cat extends CustomPainter {
  _Cat(this.t, this.color);
  final double t;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    const px = 8.0;
    final frame = (t * 14).floor() % 2;
    final x = -40 + t * (size.width - 60);
    final rows = [..._body, ..._legs[frame]];
    for (var r = 0; r < rows.length; r++) {
      for (var c = 0; c < rows[r].length; c++) {
        if (rows[r][c] == '.') continue;
        canvas.drawRect(Rect.fromLTWH(x + c * px, r * px + frame * 3, px, px),
            Paint()..color = rows[r][c] == 'o' ? navy : color);
      }
    }
  }

  @override
  bool shouldRepaint(_Cat old) => old.t != t;
}
