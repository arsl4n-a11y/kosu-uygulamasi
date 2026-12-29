import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:latlong2/latlong.dart';
import '../../core/audio/sound_synth.dart';
import '../../core/audio/voice_coach.dart';
import '../../core/data/store.dart';
import '../badges/badges_screen.dart';
import '../studio/studio_screen.dart';
import '../../core/theme/stat_card.dart';
import '../../core/l10n/strings.dart';
import '../../core/theme/app_theme.dart';
import '../../main.dart';
import '../tracking/tracker.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.settings, required this.store});
  final Store store;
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
  int _left = 0, _km = 0, _nextWater = 20;
  DateTime _lastSlow = DateTime(2000);
  LatLng? _here;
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
    final t = _tracker;
    if (t.active && t.moving.inMinutes >= _nextWater) {
      _nextWater += 20;
      _voice.say(_lang, 'water');
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(context.t('water')),
        action: SnackBarAction(label: context.t('drank'), onPressed: () => widget.store.addWater(150)),
      ));
    }
    // sudden surge: last 5 segments well above this run's average
    if (t.active && t.moving.inSeconds > 180 && t.segments.length > 10 &&
        DateTime.now().difference(_lastSlow).inMinutes >= 3) {
      final recent = t.segments.sublist(t.segments.length - 5).fold(0.0, (a, s) => a + s.kmh) / 5;
      final average = t.meters / t.moving.inSeconds * 3.6;
      if (recent > 9 && recent > average * 1.4) {
        _lastSlow = DateTime.now();
        _voice.say(_lang, 'slow');
      }
    }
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
    _nextWater = 20;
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

  Future<void> _locate() async {
    _mapReady = true;
    if (!await Tracker.ready()) return;
    final p = await Geolocator.getCurrentPosition();
    if (!mounted) return;
    setState(() => _here = LatLng(p.latitude, p.longitude));
    _map.move(_here!, 16);
  }

  Future<void> _kindness() async {
    final photo = await ImagePicker().pickImage(source: ImageSource.camera, maxWidth: 1600);
    if (photo == null) return;
    final dir = await getApplicationDocumentsDirectory();
    final stamp = DateTime.now().millisecondsSinceEpoch;
    final path = '${dir.path}/kind_$stamp.jpg';
    await photo.saveTo(path);
    if (!mounted) return;
    final id = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: navy.withOpacity(0.96),
      builder: (c) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Image.file(File(path), height: 140, width: 140, fit: BoxFit.cover),
            ),
            const SizedBox(height: 10),
            Text(context.t('ask'), style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800)),
            for (final e in kindness.entries)
              Card(
                color: Colors.white10,
                child: ListTile(
                  leading: Text(e.value, style: const TextStyle(fontSize: 30)),
                  title: Text(context.t('n_${e.key}'), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
                  subtitle: Text(context.t(e.key), style: const TextStyle(color: Colors.white70)),
                  trailing: const Text('+1 💚', style: TextStyle(color: Colors.white)),
                  onTap: () => Navigator.pop(c, e.key),
                ),
              ),
          ]),
        ),
      ),
    );
    if (id == null) return;
    await File(path).rename('${dir.path}/kind_${id}_$stamp.jpg');
    await widget.store.addBadge(id);
    _synth.badge();
  }

  Future<void> _finish() async {
    if (!_tracker.active) return;
    _tracker.finish();
    if (_tracker.meters < 20) return;
    final run = Run(DateTime.now(), _tracker.moving.inSeconds, _tracker.meters, [
      for (final s in _tracker.segments)
        [s.from.latitude, s.from.longitude, s.to.latitude, s.to.longitude, s.kmh],
    ]);
    await widget.store.addRun(run);
    if (!mounted) return;
    _voice.say(_lang, 'stretch');
    // a badge dialog is open: it has its own share button
    if (!(ModalRoute.of(context)?.isCurrent ?? true)) return;
    await Navigator.push(context, MaterialPageRoute<void>(builder: (_) => StudioScreen(widget.store, run: run)));
  }

  Widget _button(IconData icon, String key, VoidCallback onTap) => Expanded(
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: FilledButton.icon(
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(72), elevation: 14,
                shadowColor: Theme.of(context).colorScheme.primary),
            onPressed: () { _tap(); onTap(); },
            icon: Icon(icon, size: 30),
            label: Text(context.t(key), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final t = _tracker;
    final colors = Theme.of(context).colorScheme;
    final km = t.meters / 1000;
    final pace = km < 0.05 ? 0 : (t.moving.inSeconds / km).round();
    final from = t.current ?? _here, home = t.start;
    return Scaffold(
      appBar: AppBar(title: Text(context.t('app')), actions: [
        ListenableBuilder(
          listenable: widget.store,
          builder: (_, __) => Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Chip(visualDensity: VisualDensity.compact, shape: const StadiumBorder(), label: Text('⚡ ${streak(widget.store.runs, DateTime.now())}')),
          ),
        ),
      ]),
      body: SafeArea(
        child: Stack(children: [
          Column(children: [
            if (!t.active)
              ListenableBuilder(
                listenable: widget.store,
                builder: (_, __) => Wrap(spacing: 6, children: [
                  for (final shoe in widget.store.shoes)
                    ChoiceChip(
                      label: Text('👟 ${shoe.name}'),
                      selected: shoe.name == widget.store.activeShoe,
                      onSelected: (_) => widget.store.selectShoe(shoe.name),
                    ),
                ]),
              ),
            Expanded(
              child: Stack(children: [
                FlutterMap(
                  mapController: _map,
                  options: MapOptions(
                    initialCenter: const LatLng(20, 0),
                    initialZoom: 2,
                    onMapReady: _locate,
                  ),
                  children: [
                    TileLayer(
                      urlTemplate: widget.settings.map == 2
                          ? 'https://tile.opentopomap.org/{z}/{x}/{y}.png'
                          : 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'com.sizinadiniz.stride_smile',
                      tileBuilder: widget.settings.map == 0 ? darkModeTileBuilder : null,
                    ),
                    PolylineLayer(polylines: [
                      for (final s in t.segments)
                        Polyline(points: [s.from, s.to], color: colors.primary, strokeWidth: 7,
                            borderStrokeWidth: 4, borderColor: colors.primary.withOpacity(0.35)),
                    ]),
                    MarkerLayer(markers: [
                      if (home != null) Marker(point: home, child: const Icon(Icons.home, color: Colors.black, size: 30)),
                      if (from != null) Marker(point: from, child: Icon(Icons.my_location, color: Colors.blue.shade900, size: 28)),
                    ]),
                    Align(
                      alignment: Alignment.bottomLeft,
                      child: Text(widget.settings.map == 2 ? '© OpenStreetMap contributors, SRTM | © OpenTopoMap (CC-BY-SA)' : '© OpenStreetMap contributors', style: TextStyle(fontSize: 9, color: Colors.black87)),
                    ),
                  ],
                ),
                Positioned(
                  right: 12, bottom: 12,
                  child: FloatingActionButton(onPressed: _kindness, child: const Text('🐾', style: TextStyle(fontSize: 28))),
                ),
                Positioned(
                  left: 12, top: 12,
                  child: FloatingActionButton.small(
                    heroTag: 'map',
                    onPressed: () => widget.settings.setMap((widget.settings.map + 1) % 3),
                    child: const Icon(Icons.layers),
                  ),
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
              color: colors.surface,
              child: Column(children: [
                if (t.active && t.vehicle)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    color: Colors.red,
                    child: Text('⚠️ ${context.t('vehicle')}', textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900)),
                  ),
                if (t.autoPaused) Text(context.t('autoPaused'), style: TextStyle(color: colors.primary)),
                StatCard(Icons.route, context.t('distance'), '${km.toStringAsFixed(2)} km', colors.primary, size: 44),
                Row(children: [
                  Expanded(child: StatCard(Icons.timer, '⏱', t.moving.toString().split('.').first, Colors.pinkAccent)),
                  Expanded(child: StatCard(Icons.speed, '${context.t('pace')} /km',
                      pace == 0 ? '–' : '${pace ~/ 60}:${(pace % 60).toString().padLeft(2, '0')}', Colors.amber)),
                ]),
                const SizedBox(height: 8),
                Row(children: [
                  if (!t.active)
                    _button(Icons.play_arrow, 'start', _start)
                  else ...[
                    _button(t.paused ? Icons.play_arrow : Icons.pause, t.paused ? 'resume' : 'pause', t.togglePause),
                    _button(Icons.stop, 'finish', _finish),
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
