import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'badges/celebration.dart';
import '../core/data/store.dart';
import '../core/audio/sound_synth.dart';
import 'badges/milestones.dart';
import '../core/l10n/strings.dart';
import '../main.dart';
import 'badges/badges_screen.dart';
import 'home/home_screen.dart';
import 'report/report_screen.dart';
import 'settings/settings_screen.dart';

class Shell extends StatefulWidget {
  const Shell(this.settings, this.store, {super.key});
  final Settings settings;
  final Store store;
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int _tab = 0;
  final _synth = SoundSynth();
  late Set<String> _open = _unlocked();

  Set<String> _unlocked() => {for (final a in achievements(widget.store)) if (a.open) a.id};

  @override
  void initState() {
    super.initState();
    _open = _unlocked(); // what was already unlocked stays quiet
    widget.store.addListener(_celebrate);
  }

  @override
  void dispose() {
    widget.store.removeListener(_celebrate);
    super.dispose();
  }

  void _celebrate() {
    final now = _unlocked();
    final fresh = now.difference(_open);
    _open = now;
    if (fresh.isEmpty) return;
    HapticFeedback.heavyImpact();
    _synth.badge();
    final first = achievements(widget.store).firstWhere((a) => fresh.contains(a.id));
    celebrate(context, widget.store, first, fresh.length - 1);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: IndexedStack(index: _tab, children: [
          HomeScreen(settings: widget.settings, store: widget.store),
          ReportScreen(widget.store),
          BadgesScreen(widget.store),
          SettingsScreen(widget.settings, widget.store),
        ]),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _tab,
          onDestinationSelected: (i) => setState(() => _tab = i),
          destinations: [
            NavigationDestination(icon: const Icon(Icons.directions_run), label: context.t('start')),
            NavigationDestination(icon: const Icon(Icons.bar_chart), label: context.t('report')),
            NavigationDestination(icon: const Icon(Icons.emoji_events), label: context.t('badge')),
            NavigationDestination(icon: const Icon(Icons.settings), label: context.t('settings')),
          ],
        ),
      );
}
