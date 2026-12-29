import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

class Segment {
  Segment(this.from, this.to, this.kmh);
  final LatLng from, to;
  final double kmh;
}

class Tracker extends ChangeNotifier {
  StreamSubscription<Position>? _sub;
  Timer? _timer;
  Position? _anchor;
  DateTime _lastTick = DateTime.now(), _lastMove = DateTime.now();

  final segments = <Segment>[];
  LatLng? start, current;
  double meters = 0, heading = 0;
  Duration moving = Duration.zero;
  bool active = false, paused = false, vehicle = false;

  bool get autoPaused => active && !paused && DateTime.now().difference(_lastMove).inSeconds >= 8;

  /// Asks for permission; false if location is off or denied.
  static Future<bool> ready() async {
    if (!await Geolocator.isLocationServiceEnabled()) return false;
    var p = await Geolocator.checkPermission();
    if (p == LocationPermission.denied) p = await Geolocator.requestPermission();
    return p == LocationPermission.always || p == LocationPermission.whileInUse;
  }

  void begin(String title) {
    segments.clear();
    start = current = null;
    _anchor = null;
    meters = 0;
    moving = Duration.zero;
    active = true;
    paused = vehicle = false;
    _lastTick = _lastMove = DateTime.now();
    _sub = Geolocator.getPositionStream(
      locationSettings: AndroidSettings(
        accuracy: LocationAccuracy.bestForNavigation,
        intervalDuration: const Duration(seconds: 1),
        foregroundNotificationConfig: ForegroundNotificationConfig(
          notificationTitle: title, notificationText: 'GPS', enableWakeLock: true),
      ),
    ).listen(_onPosition, onError: (Object e) => debugPrint('$e'));
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      final now = DateTime.now();
      if (!paused && !autoPaused && !vehicle) moving += now.difference(_lastTick);
      _lastTick = now;
      notifyListeners();
    });
  }

  void _onPosition(Position p) {
    if (p.accuracy > 25) return; // poor fix
    current = LatLng(p.latitude, p.longitude);
    if (p.speed > 1) heading = p.heading;
    start ??= current;
    final a = _anchor;
    if (paused || a == null) {
      _anchor = paused ? null : p;
    } else {
      final d = Geolocator.distanceBetween(a.latitude, a.longitude, p.latitude, p.longitude);
      // jitter filter: ignore moves inside the noise radius
      if (d >= max(5.0, p.accuracy * 0.5)) {
        final sec = p.timestamp.difference(a.timestamp).inMilliseconds / 1000;
        final kmh = sec > 0 ? d / sec * 3.6 : 0.0;
        vehicle = kmh > 25;
        if (!vehicle) {
          meters += d;
          segments.add(Segment(LatLng(a.latitude, a.longitude), current!, kmh));
        }
        _anchor = p;
        _lastMove = DateTime.now();
      }
    }
    notifyListeners();
  }

  void togglePause() {
    paused = !paused;
    _anchor = null;
    _lastMove = DateTime.now();
    notifyListeners();
  }

  void finish() {
    _sub?.cancel();
    _timer?.cancel();
    active = false;
    notifyListeners();
  }

  @override
  void dispose() {
    _sub?.cancel();
    _timer?.cancel();
    super.dispose();
  }
}
