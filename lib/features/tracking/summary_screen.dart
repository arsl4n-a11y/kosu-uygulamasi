import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../core/data/store.dart';
import '../../core/l10n/strings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/stat_card.dart';
import '../studio/studio_screen.dart';

class SummaryScreen extends StatefulWidget {
  const SummaryScreen(this.store, this.run, {super.key});
  final Store store;
  final Run run;
  @override
  State<SummaryScreen> createState() => _SummaryScreenState();
}

class _SummaryScreenState extends State<SummaryScreen> {
  late final _title = TextEditingController(text: widget.run.title);

  @override
  void dispose() {
    widget.run.title = _title.text.trim();
    widget.store.save();
    _title.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.run;
    final km = r.meters / 1000;
    final pace = km < 0.05 ? 0 : (r.seconds / km).round();
    final avg = r.seconds == 0 ? 0.0 : km * 3600 / r.seconds;
    final top = r.route.fold(0.0, (a, s) => max(a, s[4]));
    final points = [for (final s in r.route) ...[LatLng(s[0], s[1]), LatLng(s[2], s[3])]];
    final metrics = [
      (Icons.route, 'distance', '${km.toStringAsFixed(2)} km'),
      (Icons.timer, 'duration', Duration(seconds: r.seconds).toString().split('.').first),
      (Icons.speed, 'pace', "${pace ~/ 60}'${(pace % 60).toString().padLeft(2, '0')}\""),
      (Icons.local_fire_department, 'kcal', '≈ ${(km * 60).round()}'),
      (Icons.trending_flat, 'avgSpeed', '${avg.toStringAsFixed(1)} km/h'),
      (Icons.bolt, 'maxSpeed', '${top.toStringAsFixed(1)} km/h'),
    ];
    return Scaffold(
      appBar: AppBar(title: Text(context.t('summary'))),
      body: SafeArea(
        child: ListView(padding: const EdgeInsets.all(12), children: [
          if (points.isNotEmpty)
            SizedBox(
              height: 220,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: FlutterMap(
                  options: MapOptions(initialCenter: points[points.length ~/ 2], initialZoom: 15),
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
              ),
            ),
          TextField(controller: _title, decoration: InputDecoration(labelText: context.t('runTitle'))),
          const SizedBox(height: 8),
          GridView.count(
            crossAxisCount: 3,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            childAspectRatio: 0.95,
            children: [
              for (final m in metrics) StatCard(m.$1, context.t(m.$2), m.$3, Theme.of(context).colorScheme.primary, size: 18),
            ],
          ),
          Wrap(alignment: WrapAlignment.center, spacing: 8, children: [
            for (final (i, e) in ['⚡', '😌', '😊', '😴'].indexed)
              ChoiceChip(
                label: Text('$e ${context.t('mood$i')}'),
                selected: r.mood == i,
                onSelected: (_) => setState(() => r.mood = i),
              ),
          ]),
          const SizedBox(height: 12),
          FilledButton.icon(
            icon: const Icon(Icons.share),
            label: Text(context.t('shareStory')),
            onPressed: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => StudioScreen(widget.store, run: r))),
          ),
        ]),
      ),
    );
  }
}
