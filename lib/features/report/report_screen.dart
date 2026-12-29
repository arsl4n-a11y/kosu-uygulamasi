import 'dart:convert';
import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:share_plus/share_plus.dart';
import '../../core/data/store.dart';
import '../../core/audio/sound_synth.dart';
import '../../core/theme/stat_card.dart';
import 'calendar.dart';
import '../studio/studio_screen.dart';
import '../../core/l10n/strings.dart';
import '../../core/theme/app_theme.dart';

/// Monday to Sunday: green = ran, blue = recommended rest.
class WeekDots extends StatelessWidget {
  const WeekDots(this.store, {super.key});
  final Store store;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final count = streak(store.runs, now);
    final color = Theme.of(context).colorScheme.primary;
    return Container(
      margin: const EdgeInsets.all(8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        color: color.withOpacity(0.1),
        boxShadow: [BoxShadow(color: color.withOpacity(0.15), blurRadius: 8 + count.clamp(0, 30).toDouble())],
      ),
      child: Row(crossAxisAlignment: CrossAxisAlignment.end, mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
        Text('⚡$count', style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900, color: color)),
        for (var i = 0; i < 7; i++)
          Builder(builder: (_) {
            final day = daysAgo(now, now.weekday - 1 - i);
            final state = day.isAfter(now) ? DayState.none : dayState(store.runs, day);
            final bar = switch (state) {
              DayState.ran => color,
              DayState.rest => Colors.blueAccent,
              DayState.none => Colors.grey.withOpacity(0.35),
            };
            return Container(
              width: 14,
              height: switch (state) { DayState.ran => 52, DayState.rest => 32, DayState.none => 14 },
              decoration: BoxDecoration(
                color: bar,
                borderRadius: BorderRadius.circular(8),
                boxShadow: [if (state != DayState.none) BoxShadow(color: bar, blurRadius: 10)],
              ),
            );
          }),
      ]),
    );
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
    var name = '', km = '600';
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(context.t('shoe')),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(autofocus: true, decoration: InputDecoration(labelText: context.t('shoe')), onChanged: (v) => name = v),
          TextFormField(
            initialValue: km,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(labelText: context.t('target')),
            onChanged: (v) => km = v,
          ),
        ]),
        actions: [TextButton(onPressed: () => Navigator.pop(c, true), child: Text(context.t('save')))],
      ),
    );
    final target = double.tryParse(km) ?? 600;
    if (ok == true && name.trim().isNotEmpty) await store.addShoe(name.trim(), target > 0 ? target : 600);
  }

  Future<void> _customWater(BuildContext context) async {
    var text = '';
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        content: TextField(
          autofocus: true,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(suffixText: 'ml'),
          onChanged: (v) => text = v,
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(c, true), child: Text(context.t('save')))],
      ),
    );
    final ml = int.tryParse(text) ?? 0;
    // one drink is limited to 1.5 L
    if (ok == true && ml > 0) {
      _synth.waterDrop();
      await store.addWater(ml.clamp(1, 1500).toInt());
    }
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
                StreakCalendar(store),
                Center(
                  child: SizedBox(
                    width: 150,
                    height: 150,
                    child: Stack(fit: StackFit.expand, children: [
                      CircularProgressIndicator(value: store.joy(now) / 100, strokeWidth: 16, color: color, backgroundColor: Colors.white12),
                      Center(child: Text('${store.joy(now)} %', style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w900))),
                    ]),
                  ),
                ),
                const SizedBox(height: 8),
                Text('${context.t('joy')}: ${context.t('cheer${(store.joy(now) ~/ 34).clamp(0, 2)}')}', textAlign: TextAlign.center),
                const SizedBox(height: 8),
                FilledButton.icon(
                  icon: const Icon(Icons.share),
                  label: Text(context.t('share')),
                  onPressed: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => StudioScreen(store))),
                ),
                Row(children: [
                  Expanded(child: StatCard(Icons.route, context.t('distance'), '${km.toStringAsFixed(1)} km', color)),
                  Expanded(child: StatCard(Icons.trending_up, context.t('change'),
                      before == 0 ? '–' : '${((km - before) / before * 100).round()} %', Colors.pinkAccent)),
                ]),
                Row(children: [
                  Expanded(child: StatCard(Icons.water_drop, context.t('drunk'), '${(ml / 1000).toStringAsFixed(2)} L', Colors.lightBlueAccent)),
                  Expanded(child: StatCard(Icons.bolt, context.t('activeDays'), '$active / ${now.weekday}', Colors.amber)),
                ]),
                Wrap(alignment: WrapAlignment.center, spacing: 8, children: [
                  for (final e in const {200: '🥛', 330: '🧴', 500: '🍶', 750: '🚰', 1000: '🫗'}.entries)
                    ActionChip(
                      label: Text('${e.value} ${e.key} ml'),
                      onPressed: () {
                        _synth.waterDrop();
                        store.addWater(e.key);
                      },
                    ),
                  ActionChip(label: const Text('✏️ + ml'), onPressed: () => _customWater(context)),
                  if (store.canUndo)
                    ActionChip(label: Text('↩️ ${store.lastMl} ml'), onPressed: store.undoWater),
                ]),
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.water_drop, color: Colors.lightBlueAccent),
                    title: Text('${store.waterToday} / ${store.waterGoal} ml', style: const TextStyle(fontWeight: FontWeight.w800)),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(value: (store.waterToday / store.waterGoal).clamp(0.0, 1.0), minHeight: 8, color: Colors.lightBlueAccent),
                      ),
                    ),
                  ),
                ),
                Text('🎯 ${km.toStringAsFixed(1)} / ${store.weekGoalKm} km', textAlign: TextAlign.center),
                LinearProgressIndicator(value: (km / store.weekGoalKm).clamp(0.0, 1.0), minHeight: 10),
                for (final shoe in store.shoes)
                  Card(
                    child: ListTile(
                      leading: Icon(shoe.name == store.activeShoe ? Icons.check_circle : Icons.circle_outlined, color: color),
                      title: Text('👟 ${shoe.name}  ${(shoe.health * 100).round()} %'),
                      subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        ClipRRect(borderRadius: BorderRadius.circular(8), child: LinearProgressIndicator(value: shoe.health, minHeight: 8, color: shoe.health < 0.15 ? Colors.red : color)),
                        if (shoe.health < 0.15) Text('⚠️ ${context.t('replace')}'),
                      ]),
                      onTap: () => store.selectShoe(shoe.name),
                      trailing: IconButton(icon: const Icon(Icons.delete), onPressed: () => store.removeShoe(shoe)),
                    ),
                  ),
                if (store.shoes.length < 5)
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
