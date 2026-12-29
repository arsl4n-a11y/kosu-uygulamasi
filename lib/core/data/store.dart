import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

DateTime dayOf(DateTime d) => DateTime(d.year, d.month, d.day);
DateTime daysAgo(DateTime d, int n) => DateTime(d.year, d.month, d.day - n);

/// route rows: [lat1, lng1, lat2, lng2, kmh]
class Run {
  Run(this.date, this.seconds, this.meters, this.route);
  final DateTime date;
  final int seconds;
  final double meters;
  final List<List<double>> route;

  bool get hard => meters >= 8000 || seconds >= 3000;
  Map<String, dynamic> toJson() => {'d': date.toIso8601String(), 's': seconds, 'm': meters, 'r': route};
  factory Run.fromJson(Map<String, dynamic> j) => Run(
        DateTime.parse(j['d'] as String),
        j['s'] as int,
        (j['m'] as num).toDouble(),
        [for (final row in j['r'] as List) [for (final v in row as List) (v as num).toDouble()]],
      );
}

enum DayState { ran, rest, none }

DayState dayState(List<Run> runs, DateTime day) {
  if (runs.any((r) => dayOf(r.date) == day)) return DayState.ran;
  // Smart rest shield: the day after a hard run is a recommended rest day.
  final before = daysAgo(day, 1);
  return runs.any((r) => r.hard && dayOf(r.date) == before) ? DayState.rest : DayState.none;
}

int streak(List<Run> runs, DateTime now) {
  var day = dayOf(now);
  if (dayState(runs, day) == DayState.none) day = daysAgo(day, 1); // today is still open
  var count = 0;
  while (dayState(runs, day) != DayState.none) {
    count++;
    day = daysAgo(day, 1);
  }
  return count;
}

class Store extends ChangeNotifier {
  final runs = <Run>[];
  final water = <String, int>{}; // day -> ml
  final badges = <String, int>{};
  String shoeName = '';
  double shoeMeters = 0;
  static const shoeLimit = 600000.0;
  File? _file;
  Future<void> _queue = Future.value();

  double get shoeHealth => (1 - shoeMeters / shoeLimit).clamp(0.0, 1.0);

  Future<void> load() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = _file = File('${dir.path}/stride_data.json');
    if (!await file.exists()) return;
    try {
      merge(await file.readAsString());
    } catch (e) {
      // keep the unreadable file instead of overwriting it
      await file.rename('${file.path}.${DateTime.now().millisecondsSinceEpoch}.bak');
    }
  }

  String export() => jsonEncode({
        'runs': [for (final r in runs) r.toJson()],
        'water': water,
        'badges': badges,
        'shoe': {'name': shoeName, 'm': shoeMeters},
      });

  /// Adds what is missing; throws before changing anything if the text is invalid.
  void merge(String text) {
    final j = jsonDecode(text) as Map<String, dynamic>;
    final incoming = [for (final r in j['runs'] as List) Run.fromJson(r as Map<String, dynamic>)];
    final drinks = Map<String, int>.from(j['water'] as Map);
    final shoe = j['shoe'] as Map<String, dynamic>;
    final name = shoe['name'] as String;
    final used = (shoe['m'] as num).toDouble();
    Map<String, int>.from(j['badges'] as Map? ?? {}).forEach((k, v) {
      if (v > (badges[k] ?? 0)) badges[k] = v;
    });
    final known = {for (final r in runs) r.date};
    runs.addAll(incoming.where((r) => !known.contains(r.date)));
    runs.sort((a, b) => b.date.compareTo(a.date));
    drinks.forEach((k, v) {
      if (v > (water[k] ?? 0)) water[k] = v;
    });
    if (shoeName.isEmpty) {
      shoeName = name;
      shoeMeters = used;
    }
    notifyListeners();
  }

  Future<void> addRun(Run r) {
    runs.insert(0, r);
    if (shoeName.isNotEmpty) shoeMeters += r.meters;
    return save();
  }

  Future<void> addWater(int ml) {
    final k = dayOf(DateTime.now()).toIso8601String();
    water[k] = (water[k] ?? 0) + ml;
    return save();
  }

  Future<void> addBadge(String id) {
    badges[id] = (badges[id] ?? 0) + 1;
    return save();
  }

  Future<void> setShoe(String name) {
    shoeName = name;
    shoeMeters = 0;
    return save();
  }

  Future<void> save() {
    notifyListeners();
    return _queue = _queue.then((_) async {
      final tmp = File('${_file!.path}.tmp');
      await tmp.writeAsString(export(), flush: true);
      await tmp.rename(_file!.path);
    }).catchError((Object e) => debugPrint('save failed: $e'));
  }
}
