import 'package:flutter/material.dart';
import '../../core/data/store.dart';
import '../../core/l10n/strings.dart';
import 'gallery_screen.dart';
import 'milestones.dart';

const kindness = {'cat': '🐾', 'bird': '🕊️', 'tree': '🌱', 'smile': '😄', 'clean': '♻️', 'help': '🤝', 'bridge': '💞', 'explore': '🧭'};
const secrets = {'dawn': '🌅', 'owl': '🌙', 'fairy': '💧', 'worn': '👟'};

Color frame(num n) => n >= 50 ? const Color(0xFF7DF9FF)
    : n >= 15 ? const Color(0xFFFFD45C)
    : n >= 5 ? const Color(0xFFCBD5E1)
    : const Color(0xFFCD7F32);

class BadgesScreen extends StatefulWidget {
  const BadgesScreen(this.store, {super.key});
  final Store store;
  @override
  State<BadgesScreen> createState() => _BadgesScreenState();
}

class _BadgesScreenState extends State<BadgesScreen> with SingleTickerProviderStateMixin {
  late final _shine = AnimationController(vsync: this, duration: const Duration(seconds: 3))..repeat();

  @override
  void dispose() {
    _shine.dispose();
    super.dispose();
  }

  Widget _card(BuildContext context, Achievement a) {
    final lang = Localizations.localeOf(context).languageCode;
    final color = Theme.of(context).colorScheme.primary;
    final hidden = a.secret && !a.open;
    final card = Card(
      child: ListTile(
        leading: Container(
          width: 52,
          height: 52,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(width: 3, color: a.open ? frame(a.value >= a.target && a.target == 1 ? a.value : 1) : Colors.grey),
          ),
          child: Text(hidden ? '❔' : a.emoji, style: const TextStyle(fontSize: 26)),
        ),
        title: Text(hidden ? '???' : a.title(lang), style: const TextStyle(fontWeight: FontWeight.w800)),
        subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(hidden ? '${a.emoji} …' : a.rule(lang)),
          if (!hidden) LinearProgressIndicator(value: (a.value / a.target).clamp(0.0, 1.0).toDouble()),
          if (a.target > 1) Text('${a.value.toStringAsFixed(a.value is int ? 0 : 1)} / ${a.target} ${a.unit}'),
        ]),
        trailing: Chip(
          label: Text(context.t(a.open ? 'unlocked' : 'locked'), style: const TextStyle(fontSize: 10)),
          backgroundColor: a.open ? color.withOpacity(0.3) : null,
        ),
      ),
    );
    if (!a.open) return card;
    return AnimatedBuilder(
      animation: _shine,
      child: card,
      builder: (_, child) => Container(
        foregroundDecoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: LinearGradient(
            begin: Alignment(-3 + 6 * _shine.value, -1),
            end: Alignment(-2 + 6 * _shine.value, 1),
            colors: const [Color(0x00FFFFFF), Color(0x33FFFFFF), Color(0x00FFFFFF)],
          ),
        ),
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(context.t('badge')), actions: [
          TextButton.icon(
            icon: const Icon(Icons.photo_library),
            label: Text(context.t('memories')),
            onPressed: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const GalleryScreen())),
          ),
        ]),
        body: ListenableBuilder(
          listenable: widget.store,
          builder: (context, _) {
            final all = achievements(widget.store);
            return ListView.builder(
              padding: const EdgeInsets.all(8),
              itemCount: all.length,
              itemBuilder: (context, i) => _card(context, all[i]),
            );
          },
        ),
      );
}
