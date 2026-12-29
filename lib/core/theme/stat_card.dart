import 'package:flutter/material.dart';

class StatCard extends StatelessWidget {
  const StatCard(this.icon, this.label, this.value, this.color, {super.key, this.size = 24});
  final IconData icon;
  final String label, value;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final base = dark ? const Color(0xFF1E293B) : Colors.white;
    return Container(
      margin: const EdgeInsets.all(5),
      padding: const EdgeInsets.all(12),
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: LinearGradient(colors: [Color.alphaBlend(color.withOpacity(0.28), base), base]),
        border: Border.all(color: color.withOpacity(0.6)),
        boxShadow: [BoxShadow(color: color.withOpacity(0.25), blurRadius: 14)],
      ),
      child: Column(children: [
        Icon(icon, color: dark ? color : Colors.black),
        FittedBox(child: Text(value, style: TextStyle(fontSize: size, fontWeight: FontWeight.w900))),
        Text(label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12)),
      ]),
    );
  }
}
