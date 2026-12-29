import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import '../../core/audio/sound_synth.dart';
import '../../core/audio/voice_coach.dart';
import '../../core/l10n/strings.dart';
import '../../core/theme/app_theme.dart';
import '../../main.dart';
import '../tracking/tracker.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.settings});
  final Settings settings;
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _synth = SoundSynth();
  final _voice = VoiceCoach();
  final _tracker = Tracker();
  final _map = MapController();
  Timer? _count;
  int _left = 0, _km = 0;
  bool _mapReady = false, _vehicle = false, _starting = false;

  @override
  void initState() {
    super.initState();
    _tracker.addListener(_onTrack);
  }

  @override
  void dispose() {
    _count?.cancel();
    _tracker.dispose();
    super.dispose();
  }

  String get _lang => Localizations.localeOf(context).languageCode;

  void _onTrack() {
    final c = _tracker.current;
    if (c != null && _mapReady) _map.move(c, 17);
    final km = _tracker.meters ~/ 1000;
    if (km > _km) _voice.say(_lang, 'km', n: _km = km);
    if (_tracker.vehicle && !_vehicle) _snack('vehicle');
    _vehicle = _tracker.vehicle;
    setState(() {});
  }

  void _snack(String key) => ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text(context.t(key))));

  void _tap() {
    HapticFeedback.mediumImpact();
    SystemSound.play(SystemSoundType.click);
  }

  Future<void> _start() async {
    if (_starting) return;
    _starting = true;
    final ok = await Tracker.ready();
    if (!mounted) return;
    if (!ok) {
      _starting = false;
      return _snack('needGps');
    }
    _km = 0;
    if (!widget.settings.countdown) return _go();
    setState(() => _left = 3);
    _synth.countdown();
    _count = Timer.periodic(const Duration(seconds: 1), (t) {
      HapticFeedback.heavyImpact();
      setState(() => _left--);
      if (_left == 0) {
        t.cancel();
        _go();
      }
    });
  }

  void _go() {
    _starting = false;
    _tracker.begin(context.t('app'));
  }

  Widget _stat(String label, String value, {double size = 30}) => Column(children: [
        Text(value, style: TextStyle(fontSize: size, fontWeight: FontWeight.w900,
            fontFeatures: const [FontFeature.tabularFigures()])),
        Text(label, style: const TextStyle(fontSize: 13)),
      ]);

  Widget _button(IconData icon, String key, VoidCallback onTap) => Expanded(
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: FilledButton.icon(
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(76)),
            onPressed: () { _tap(); onTap(); },
            icon: Icon(icon, size: 30),
            label: Text(context.t(key), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
          ),
        ),
      );

  void _settings() => showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        builder: (_) => ListenableBuilder(
          listenable: widget.settings,
          builder: (context, _) {
            final s = widget.settings;
            return SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Wrap(spacing: 12, children: [
                    for (final p in AppPalette.values.where((p) => p != AppPalette.gold))
                      IconButton(
                        iconSize: 44,
                        icon: Icon(s.palette == p ? Icons.check_circle : Icons.circle, color: p.primary),
                        onPressed: () => s.setPalette(p),
                      ),
                  ]),
                  SwitchListTile(title: Text(context.t('sun')), value: s.sun, onChanged: s.setSun),
                  SwitchListTile(title: Text(context.t('countdown')), value: s.countdown, onChanged: s.setCountdown),
                  DropdownButton<String>(
                    isExpanded: true,
                    value: s.language,
                    items: [
                      DropdownMenuItem(value: '', child: Text(context.t('system'))),
                      for (final e in languageNames.entries)
                        DropdownMenuItem(value: e.key, child: Text(e.value)),
                    ],
                    onChanged: (v) => s.setLanguage(v!),
                  ),
                  Wrap(spacing: 8, children: [
                    for (final e in {
                      'drop': _synth.waterDrop,
                      'badge': _synth.badge,
                      'shutter': _synth.shutter,
                    }.entries)
                      OutlinedButton(onPressed: e.value, child: Text(context.t(e.key))),
                    OutlinedButton(
                      onPressed: () async {
                        final lang = Localizations.localeOf(context).languageCode;
                        if (!await _voice.say(lang, 'water') && mounted) {
                          Navigator.of(context).pop();
                          _snack('noVoice');
                        }
                      },
                      child: const Icon(Icons.record_voice_over),
                    ),
                  ]),
                ]),
              ),
            );
          },
        ),
      );

  @override
  Widget build(BuildContext context) {
    final t = _tracker;
    final colors = Theme.of(context).colorScheme;
    final km = t.meters / 1000;
    final pace = km < 0.05 ? 0 : (t.moving.inSeconds / km).round();
    final from = t.current, home = t.start;
    return Scaffold(
      appBar: AppBar(title: Text(context.t('app')), actions: [
        IconButton(icon: const Icon(Icons.tune), onPressed: _settings),
      ]),
      body: SafeArea(
        child: Stack(children: [
          Column(children: [
            Expanded(
              child: Stack(children: [
                FlutterMap(
                  mapController: _map,
                  options: MapOptions(
                    initialCenter: const LatLng(20, 0),
                    initialZoom: 2,
                    onMapReady: () => _mapReady = true,
                  ),
                  children: [
                    TileLayer(
                      urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'com.sizinadiniz.stride_smile',
                    ),
                    PolylineLayer(polylines: [
                      for (final s in t.segments)
                        Polyline(points: [s.from, s.to], color: paceColor(s.kmh), strokeWidth: 6),
                    ]),
                    MarkerLayer(markers: [
                      if (home != null) Marker(point: home, child: const Icon(Icons.home, color: Colors.black, size: 30)),
                      if (from != null) Marker(point: from, child: Icon(Icons.my_location, color: Colors.blue.shade900, size: 28)),
                    ]),
                    const SimpleAttributionWidget(source: Text('OpenStreetMap contributors')),
                  ],
                ),
                // compass back to the start point
                if (t.active && from != null && home != null)
                  Positioned(
                    top: 12, right: 12,
                    child: Chip(
                      avatar: Transform.rotate(
                        angle: (Geolocator.bearingBetween(from.latitude, from.longitude, home.latitude, home.longitude) - t.heading) * pi / 180,
                        child: const Icon(Icons.navigation),
                      ),
                      label: Text('${Geolocator.distanceBetween(from.latitude, from.longitude, home.latitude, home.longitude).round()} m'),
                    ),
                  ),
              ]),
            ),
            Container(
              padding: const EdgeInsets.all(14),
              color: widget.settings.sun ? Colors.white : navyCard,
              child: Column(children: [
                if (t.autoPaused) Text(context.t('autoPaused'), style: TextStyle(color: colors.primary)),
                _stat(context.t('distance'), '${km.toStringAsFixed(2)} km', size: 58),
                Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
                  _stat('⏱', t.moving.toString().split('.').first),
                  _stat('${context.t('pace')} /km', pace == 0 ? '–' : '${pace ~/ 60}:${(pace % 60).toString().padLeft(2, '0')}'),
                ]),
                const SizedBox(height: 8),
                Row(children: [
                  if (!t.active)
                    _button(Icons.play_arrow, 'start', _start)
                  else ...[
                    _button(t.paused ? Icons.play_arrow : Icons.pause, t.paused ? 'resume' : 'pause', t.togglePause),
                    _button(Icons.stop, 'finish', t.finish),
                  ],
                ]),
              ]),
            ),
          ]),
          if (_left > 0)
            Positioned.fill(
              child: ColoredBox(
                color: navy.withOpacity(0.94),
                child: Center(child: Text('$_left',
                    style: TextStyle(fontSize: 220, fontWeight: FontWeight.w900,
                        color: widget.settings.palette.primary))),
              ),
            ),
        ]),
      ),
    );
  }
}
