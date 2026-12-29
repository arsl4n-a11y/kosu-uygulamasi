import 'package:flutter/material.dart';

/// Tabby cat on a 24x24 pixel grid; frame 0 or 1 moves legs and tail.
class CatPainter extends CustomPainter {
  CatPainter(this.frame);
  final int frame;

  @override
  void paint(Canvas canvas, Size size) {
    final px = size.width / 24;
    const fur = Color(0xFFE8892B), stripe = Color(0xFF8A4B16), white = Color(0xFFFFF7EC), dark = Color(0xFF2B1A0E);
    void box(int x, int y, int w, int h, Color c) => canvas.drawRect(
        Rect.fromLTWH(x * px, y * px, w * px + 0.5, h * px + 0.5), Paint()..color = c);
    final f = frame;
    box(2, 6 + f, 2, 7 - f, fur); box(2, 6 + f, 2, 2, stripe); box(3, 12, 3, 2, fur); // tail
    box(5, 11, 11, 7, fur);
    for (final x in [7, 10, 13]) {
      box(x, 11, 1, 3, stripe);
    }
    box(13, 14, 4, 4, white); // chest
    box(13, 4, 9, 9, fur);
    box(13, 2 + f, 2, 2, fur); box(20, 2 + f, 2, 2, fur); // ears
    box(14, 3 + f, 1, 1, const Color(0xFFFF8FB0)); box(20, 3 + f, 1, 1, const Color(0xFFFF8FB0));
    box(17, 4, 1, 3, stripe); box(15, 4, 1, 2, stripe); box(19, 4, 1, 2, stripe);
    box(15, 7, 2, 2, const Color(0xFF3DDC84)); box(19, 7, 2, 2, const Color(0xFF3DDC84)); // eyes
    box(16, 7, 1, 2, dark); box(19, 7, 1, 2, dark);
    box(16, 10, 4, 3, white); box(17, 10, 2, 1, const Color(0xFFFF6F91)); // muzzle, nose
    for (final y in [10, 12]) {
      box(11, y, 4, 1, white.withOpacity(0.8)); box(21, y, 3, 1, white.withOpacity(0.8)); // whiskers
    }
    for (final leg in [(5, -1), (8, 1), (12, -1), (15, 1)]) {
      final x = leg.$1 + (f == 0 ? leg.$2 : 0);
      box(x, 18, 2, 3, fur); box(x, 21, 2, 1, white);
    }
  }

  @override
  bool shouldRepaint(CatPainter old) => old.frame != frame;
}
