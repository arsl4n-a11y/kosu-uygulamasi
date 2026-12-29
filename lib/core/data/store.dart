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
  String title = '';
  int mood = -1;

  bool get hard => meters >= 8000 || seconds >= 3000;
  Map<String, dynamic> toJson() => {'d': date.toIso8601String(), 's': seconds, 'm': meters, 'r': route, 't': title, 'md': mood};
  factory Run.fromJson(Map<String, dynamic> j) => Run(
        DateTime.parse(j['d'] as String),
        j['s'] as int,
        (j['m'] as num).toDouble(),
        [for (final row in j['r'] as List) [for (final v in row as List) (v as num).toDouble()]],
      )
        ..title = j['t'] as String? ?? ''
        ..mood = j['md'] as int? ?? -1;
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

class Shoe {
  Shoe(this.name, this.limit, [this.used = 0]);
  final String name;
  final double limit; // metres
  double used;
  double get health => (1 - used / limit).clamp(0.0, 1.0);
}

class Store extends ChangeNotifier {
  final runs = <Run>[];
  final water = <String, int>{}; // day -> ml
  final badges = <String, int>{};
  final good = <String, int>{}; // day -> kind deeds
  final shoes = <Shoe>[];
  String activeShoe = '';
  static const waterCap = 6000; // ml per day
  int waterGoal = 2000, weekGoalKm = 15;
  int _lastMl = 0;
  String _lastDay = '';
  DateTime _lastAt = DateTime(2000);
  File? _file;
  Future<void> _queue = Future.value();

  /// Weekly score: 40% distance (15 km), 40% water (2 L a day), 20% three kind deeds.
  int joy(DateTime now) {
    final monday = daysAgo(now, now.weekday - 1);
    int sum(Map<String, int> m) => m.entries
        .where((e) => !DateTime.parse(e.key).isBefore(monday))
        .fold(0, (a, e) => a + e.value);
    final km = runs.where((r) => !r.date.isBefore(monday)).fold(0.0, (a, r) => a + r.meters) / 1000;
    double part(double v) => v.clamp(0.0, 1.0);
    return (part(km / weekGoalKm) * 40 + part(sum(water) / (waterGoal * now.weekday)) * 40 + part(sum(good) / 3) * 20).round();
  }

  void _award(String id) => badges[id] = (badges[id] ?? 0) + 1;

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
        'good': good,
        'goals': [waterGoal, weekGoalKm],
        'shoes': [for (final s in shoes) {'name': s.name, 'limit': s.limit, 'm': s.used}],
        'active': activeShoe,
      });

  /// Adds what is missing; throws before changing anything if the text is invalid.
  void merge(String text) {
    final j = jsonDecode(text) as Map<String, dynamic>;
    final incoming = [for (final r in j['runs'] as List) Run.fromJson(r as Map<String, dynamic>)];
    final drinks = Map<String, int>.from(j['water'] as Map);
    // 'shoe' is the single-shoe format of earlier backups
    final list = (j['shoes'] as List?) ?? [if (j['shoe'] != null) j['shoe']];
    final incomingShoes = [
      for (final x in list.cast<Map>())
        if ((x['name'] as String).isNotEmpty)
          Shoe(x['name'] as String, (x['limit'] as num? ?? 600000).toDouble(), (x['m'] as num).toDouble())
    ];
    Map<String, int>.from(j['badges'] as Map? ?? {}).forEach((k, v) {
      if (v > (badges[k] ?? 0)) badges[k] = v;
    });
    final known = {for (final r in runs) r.date};
    runs.addAll(incoming.where((r) => !known.contains(r.date)));
    runs.sort((a, b) => b.date.compareTo(a.date));
    drinks.forEach((k, v) {
      if (v > (water[k] ?? 0)) water[k] = v;
    });
    for (final s in incomingShoes) {
      if (shoes.length < 5 && !shoes.any((o) => o.name == s.name)) shoes.add(s);
    }
    if (activeShoe.isEmpty && shoes.isNotEmpty) activeShoe = j['active'] as String? ?? shoes.first.name;
    Map<String, int>.from(j['good'] as Map? ?? {}).forEach((k, v) {
      if (v > (good[k] ?? 0)) good[k] = v;
    });
    final goals = j['goals'] as List?;
    if (goals != null) {
      waterGoal = goals[0] as int;
      weekGoalKm = goals[1] as int;
    }
    notifyListeners();
  }

  Future<void> addRun(Run r) {
    runs.insert(0, r);
    for (final s in shoes.where((s) => s.name == activeShoe)) {
      final before = s.health;
      s.used += r.meters;
      if (before >= 0.15 && s.health < 0.15) _award('worn');
    }
    if (r.date.hour >= 4 && r.date.hour < 7) _award('dawn');
    if (r.date.hour >= 22 || r.date.hour < 4) _award('owl');
    return save();
  }

  int get waterToday => water[dayOf(DateTime.now()).toIso8601String()] ?? 0;
  bool get canUndo => _lastMl > 0 && DateTime.now().difference(_lastAt).inMinutes < 5;
  int get lastMl => _lastMl;

  Future<void> addWater(int ml) {
    final k = dayOf(DateTime.now()).toIso8601String();
    final before = water[k] ?? 0;
    final added = ml.clamp(0, (waterCap - before).clamp(0, waterCap)).toInt();
    if (added == 0) return Future.value();
    water[k] = before + added;
    if (before < waterGoal && before + added >= waterGoal) _award('fairy');
    _lastMl = added;
    _lastDay = k;
    _lastAt = DateTime.now();
    return save();
  }

  Future<void> undoWater() {
    if (!canUndo) return Future.value();
    final before = water[_lastDay] ?? 0;
    water[_lastDay] = before - _lastMl;
    // take the badge back if this log was what reached the goal
    if (before >= waterGoal && before - _lastMl < waterGoal && (badges['fairy'] ?? 0) > 0) {
      badges['fairy'] = badges['fairy']! - 1;
    }
    _lastMl = 0;
    return save();
  }

  Future<void> setGoals(int ml, int km) {
    waterGoal = ml;
    weekGoalKm = km;
    return save();
  }

  Future<void> addBadge(String id) {
    _award(id);
    if (id != 'coffee') {
      final k = dayOf(DateTime.now()).toIso8601String();
      good[k] = (good[k] ?? 0) + 1;
    }
    return save();
  }

  Future<void> addShoe(String name, double km) {
    if (shoes.length >= 5 || shoes.any((s) => s.name == name)) return Future.value();
    shoes.add(Shoe(name, km * 1000));
    activeShoe = name;
    return save();
  }

  Future<void> selectShoe(String name) {
    activeShoe = name;
    return save();
  }

  Future<void> removeShoe(Shoe s) {
    shoes.remove(s);
    if (activeShoe == s.name) activeShoe = shoes.isEmpty ? '' : shoes.first.name;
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
