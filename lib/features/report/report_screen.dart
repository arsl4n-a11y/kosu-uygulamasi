import 'dart:convert';
import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:share_plus/share_plus.dart';
import '../../core/data/store.dart';
import '../../core/audio/sound_synth.dart';
import '../../core/theme/stat_card.dart';
import '../../core/l10n/strings.dart';
import '../../core/theme/app_theme.dart';

/// Monday to Sunday: green = ran, blue = recommended rest.
class WeekDots extends StatelessWidget {
  const WeekDots(this.store, {super.key});
  final Store store;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final names = MaterialLocalizations.of(context).narrowWeekdays; // Sunday first
    return Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
      Text('🔥 ${streak(store.runs, now)}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
      for (var i = 0; i < 7; i++)
        Builder(builder: (_) {
          final day = daysAgo(now, now.weekday - 1 - i);
          final state = day.isAfter(now) ? DayState.none : dayState(store.runs, day);
          return CircleAvatar(
            radius: 15,
            backgroundColor: switch (state) {
              DayState.ran => Colors.green,
              DayState.rest => Colors.blue,
              DayState.none => Colors.grey.withOpacity(0.3),
            },
            child: Text(names[(i + 1) % 7]),
          );
        }),
    ]);
  }
}

class ReportScreen extends StatelessWidget {
  const ReportScreen(this.store, {super.key});
  final Store store;
  static final _synth = SoundSynth();

  Future<void> _export() => SharePlus.instance.share(ShareParams(
        files: [XFile.fromData(utf8.encode(store.export()), mimeType: 'application/json')],
        fileNameOverrides: ['stride_backup.json'],
      ));

  Future<void> _import(BuildContext context) async {
    final file = await openFile();
    if (file == null) return;
    try {
      store.merge(await file.readAsString());
      await store.save();
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.t('badFile'))));
      }
    }
  }

  Future<void> _newShoe(BuildContext context) async {
    var name = '';
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(context.t('shoe')),
        content: TextField(autofocus: true, onChanged: (v) => name = v),
        actions: [TextButton(onPressed: () => Navigator.pop(c, true), child: Text(context.t('save')))],
      ),
    );
    if (ok == true && name.trim().isNotEmpty) await store.setShoe(name.trim());
  }

  void _openRoute(BuildContext context, Run r) {
    if (r.route.isEmpty) return;
    Navigator.push(context, MaterialPageRoute<void>(builder: (_) => Scaffold(
          appBar: AppBar(),
          body: FlutterMap(
            options: MapOptions(initialCenter: LatLng(r.route.first[0], r.route.first[1]), initialZoom: 15),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.sizinadiniz.stride_smile',
              ),
              PolylineLayer(polylines: [
                for (final s in r.route)
                  Polyline(points: [LatLng(s[0], s[1]), LatLng(s[2], s[3])], color: paceColor(s[4]), strokeWidth: 6),
              ]),
              const SimpleAttributionWidget(source: Text('OpenStreetMap contributors')),
            ],
          ),
        )));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(context.t('report'))),
        body: ListenableBuilder(
          listenable: store,
          builder: (context, _) {
            final now = DateTime.now();
            final monday = daysAgo(now, now.weekday - 1);
            final last = daysAgo(monday, 7);
            final week = store.runs.where((r) => !r.date.isBefore(monday)).toList();
            double sum(Iterable<Run> l) => l.fold(0.0, (a, r) => a + r.meters) / 1000;
            final km = sum(week);
            final before = sum(store.runs.where((r) => !r.date.isBefore(last) && r.date.isBefore(monday)));
            final ml = store.water.entries
                .where((e) => !DateTime.parse(e.key).isBefore(monday))
                .fold(0, (a, e) => a + e.value);
            final active = week.map((r) => dayOf(r.date)).toSet().length;
            final color = Theme.of(context).colorScheme.primary;
            return SafeArea(
              child: ListView(padding: const EdgeInsets.all(12), children: [
                WeekDots(store),
                Row(children: [
                  Expanded(child: StatCard(Icons.route, context.t('distance'), '${km.toStringAsFixed(1)} km', color)),
                  Expanded(child: StatCard(Icons.trending_up, context.t('change'),
                      before == 0 ? '–' : '${((km - before) / before * 100).round()} %', Colors.pinkAccent)),
                ]),
                Row(children: [
                  Expanded(child: StatCard(Icons.water_drop, context.t('drunk'), '${(ml / 1000).toStringAsFixed(2)} L', Colors.lightBlueAccent)),
                  Expanded(child: StatCard(Icons.bolt, context.t('activeDays'), '$active / ${now.weekday}', Colors.amber)),
                ]),
                FilledButton.icon(
                  icon: const Icon(Icons.water_drop),
                  label: const Text('+ 200 ml'),
                  onPressed: () {
                    _synth.waterDrop();
                    store.addWater(200);
                  },
                ),
                if (store.shoeName.isNotEmpty) ...[
                  StatCard(Icons.directions_run, store.shoeName, '${(store.shoeHealth * 100).round()} %', Colors.greenAccent),
                  LinearProgressIndicator(
                    value: store.shoeHealth,
                    minHeight: 14,
                    borderRadius: BorderRadius.circular(8),
                    color: store.shoeHealth < 0.15 ? Colors.red : Colors.greenAccent,
                  ),
                  if (store.shoeHealth < 0.15) Text('⚠️ ${context.t('replace')}'),
                ],
                OutlinedButton.icon(
                  icon: const Icon(Icons.add),
                  label: Text(context.t('addShoe')),
                  onPressed: () => _newShoe(context),
                ),
                Wrap(spacing: 8, children: [
                  OutlinedButton(onPressed: _export, child: Text(context.t('export'))),
                  OutlinedButton(onPressed: () => _import(context), child: Text(context.t('import'))),
                ]),
                for (final r in store.runs)
                  ListTile(
                    leading: const Icon(Icons.directions_run),
                    title: Text('${(r.meters / 1000).toStringAsFixed(2)} km, ${Duration(seconds: r.seconds).toString().split('.').first}'),
                    subtitle: Text(MaterialLocalizations.of(context).formatMediumDate(r.date)),
                    onTap: () => _openRoute(context, r),
                  ),
              ]),
            );
          },
        ),
      );
}
