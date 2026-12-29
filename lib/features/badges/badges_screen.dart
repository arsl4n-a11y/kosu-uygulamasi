import 'package:flutter/material.dart';
import '../../core/data/store.dart';
import '../../core/l10n/strings.dart';

const kindness = {'cat': '🐾', 'bird': '🕊️', 'tree': '🌱', 'smile': '😄'};

Color frame(int n) => n >= 50 ? const Color(0xFF7DF9FF)
    : n >= 15 ? const Color(0xFFFFD45C)
    : n >= 5 ? const Color(0xFFCBD5E1)
    : const Color(0xFFCD7F32);

class BadgesScreen extends StatelessWidget {
  const BadgesScreen(this.store, {super.key});
  final Store store;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(context.t('badge'))),
        body: ListenableBuilder(
          listenable: store,
          builder: (context, _) => GridView.count(
            crossAxisCount: 2,
            padding: const EdgeInsets.all(12),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            children: [
              for (final e in {...kindness, 'coffee': '☕'}.entries)
                Builder(builder: (context) {
                  final n = store.badges[e.key] ?? 0;
                  return Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(24),
                      color: Theme.of(context).colorScheme.primary.withOpacity(n > 0 ? 0.18 : 0.05),
                      border: Border.all(width: 4, color: n > 0 ? frame(n) : Colors.grey),
                    ),
                    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Text(n > 0 ? e.value : '🔒', style: const TextStyle(fontSize: 52)),
                      if (e.key != 'coffee') Text(context.t(e.key), textAlign: TextAlign.center),
                      Text('x$n', style: const TextStyle(fontWeight: FontWeight.w900)),
                    ]),
                  );
                }),
            ],
          ),
        ),
      );
}
