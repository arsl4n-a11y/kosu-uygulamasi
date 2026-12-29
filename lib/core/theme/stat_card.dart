import 'package:flutter/material.dart';

class StatCard extends StatelessWidget {
  const StatCard(this.icon, this.label, this.value, this.color, {super.key, this.size = 24});
  final IconData icon;
  final String label, value;
  final Color color;
  final double size;
  static int style = 0; // 0 glass, 1 pastel, 2 retro

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final base = dark ? const Color(0xFF1E293B) : Colors.white;
    return Container(
      margin: const EdgeInsets.all(5),
      padding: const EdgeInsets.all(12),
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(style == 2 ? 0 : 22),
        gradient: LinearGradient(colors: style == 1
            ? [Colors.white, Colors.white]
            : [color.withOpacity(0.3), base.withOpacity(0.55)]),
        border: Border.all(color: color.withOpacity(0.6), width: style == 2 ? 4 : 1),
        boxShadow: [
          BoxShadow(
            color: style == 1 ? Colors.black12 : color.withOpacity(0.25),
            blurRadius: style == 2 ? 0 : 14,
            offset: style == 2 ? const Offset(4, 4) : Offset.zero,
          ),
        ],
      ),
      child: Column(children: [
        Icon(icon, color: dark ? color : Colors.black),
        FittedBox(child: Text(value, style: TextStyle(fontSize: size, fontWeight: FontWeight.w900))),
        Text(label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12)),
      ]),
    );
  }
}
