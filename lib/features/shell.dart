import 'package:flutter/material.dart';
import '../core/data/store.dart';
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
