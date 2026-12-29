import '../../core/data/store.dart';

class Badge3 {
  const Badge3(this.emoji, this.label, this.open, {this.secret = false});
  final String emoji, label;
  final bool open, secret;
}

int _bestStreak(List<Run> runs) {
  final days = <DateTime>{};
  for (final r in runs) {
    days.add(dayOf(r.date));
    if (r.hard) days.add(daysAgo(r.date, -1));
  }
  var best = 0;
  for (final d in days.where((d) => !days.contains(daysAgo(d, 1)))) {
    var n = 1;
    while (days.contains(daysAgo(d, -n))) {
      n++;
    }
    if (n > best) best = n;
  }
  return best;
}

/// Number-based badges need no translation.
List<Badge3> milestones(Store s) {
  final km = s.runs.fold(0.0, (a, r) => a + r.meters) / 1000;
  final longest = s.runs.fold(0.0, (a, r) => r.meters > a ? r.meters : a) / 1000;
  final litres = s.water.values.fold(0, (a, v) => a + v) / 1000;
  final deeds = s.good.values.fold(0, (a, v) => a + v);
  final best = _bestStreak(s.runs);
  List<Badge3> tier(String emoji, String unit, num value, List<int> steps) =>
      [for (final n in steps) Badge3(emoji, '$n $unit', value >= n)];
  bool any(bool Function(Run) test) => s.runs.any(test);
  String two(Run r) => (r.meters / 1000).toStringAsFixed(2);
  return [
    ...tier('🌍', 'km Σ', km, [1, 5, 10, 25, 50, 100, 250, 500, 1000]),
    ...tier('👣', '×', s.runs.length, [1, 5, 10, 25, 50, 100]),
    ...tier('🔥', '📅', best, [3, 7, 14, 30, 100]),
    ...tier('🚀', 'km', longest, [3, 5, 10, 21, 42]),
    ...tier('💧', 'L', litres, [5, 25, 50, 100]),
    ...tier('💚', '×', deeds, [5, 15, 50]),
    Badge3('🎯', '5.00 / 10.00', any((r) => two(r) == '5.00' || two(r) == '10.00'), secret: true),
    Badge3('🔄', '4.44', any((r) => const ['1.11', '2.22', '3.33', '4.44'].contains(two(r))), secret: true),
    Badge3('👠', '23:59', any((r) => r.date.hour == 23 && r.date.minute == 59), secret: true),
  ];
}

int unlocked(Store s) =>
    milestones(s).where((b) => b.open).length + s.badges.values.where((n) => n > 0).length;
