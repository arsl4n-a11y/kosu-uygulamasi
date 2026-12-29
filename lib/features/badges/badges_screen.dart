import 'package:flutter/material.dart';
import '../../core/audio/sound_synth.dart';
import '../../core/data/store.dart';
import '../../core/l10n/strings.dart';
import 'gallery_screen.dart';
import 'milestones.dart';

const kindness = {'cat': '🐾', 'bird': '🕊️', 'tree': '🌱', 'smile': '😄'};
const secrets = {'dawn': '🌅', 'owl': '🌙', 'fairy': '💧', 'worn': '👟'};

Color frame(int n) => n >= 50 ? const Color(0xFF7DF9FF)
    : n >= 15 ? const Color(0xFFFFD45C)
    : n >= 5 ? const Color(0xFFCBD5E1)
    : const Color(0xFFCD7F32);

class BadgesScreen extends StatelessWidget {
  const BadgesScreen(this.store, {super.key});
  final Store store;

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
          listenable: store,
          builder: (context, _) => GridView.count(
            crossAxisCount: 2,
            padding: const EdgeInsets.all(12),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            children: [
              for (final e in {...kindness, 'coffee': '☕', ...secrets}.entries)
                Builder(builder: (context) {
                  final n = store.badges[e.key] ?? 0;
                  final hidden = n == 0 && secrets.containsKey(e.key);
                  return InkWell(
                    onTap: n > 0 ? () => SoundSynth().badge() : null,
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(24),
                        color: Theme.of(context).colorScheme.primary.withOpacity(n > 0 ? 0.18 : 0.05),
                        border: Border.all(width: 4, color: n > 0 ? frame(n) : Colors.grey),
                      ),
                      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                        Text(n > 0 ? e.value : '🔒', style: const TextStyle(fontSize: 48)),
                        Text(hidden ? '???' : context.t('n_${e.key}'),
                            textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w800)),
                        Text(hidden ? '${e.value} …' : 'x$n'),
                      ]),
                    ),
                  );
                }),
              for (final b in milestones(store))
                Card(
                  color: b.open ? Theme.of(context).colorScheme.primary.withOpacity(0.25) : null,
                  child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Text(b.open ? b.emoji : '🔒', style: const TextStyle(fontSize: 40)),
                    Text(b.secret && !b.open ? '???' : b.label, style: const TextStyle(fontWeight: FontWeight.w800)),
                    if (b.secret && !b.open) Text('${b.emoji} …'),
                  ]),
                ),
            ],
          ),
        ),
      );
}
