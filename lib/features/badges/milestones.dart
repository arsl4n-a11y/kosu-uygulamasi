import '../../core/data/store.dart';
import '../../core/l10n/strings.dart';
import 'badges_screen.dart';

class Achievement {
  const Achievement(this.id, this.emoji, this.value, this.target, {this.label, this.cond, this.unit = '', this.secret = false});
  final String id, emoji, unit;
  final String? label, cond; // null label = translated 'n_id'
  final num value, target;
  final bool secret;
  bool get open => value >= target;
  String title(String lang) => label ?? tr(lang, 'n_$id');
  String rule(String lang) => cond == null ? label ?? '' : tr(lang, cond!, n: cond!.startsWith('c_') ? target : null);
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

List<Achievement> achievements(Store s) {
  final km = s.runs.fold(0.0, (a, r) => a + r.meters) / 1000;
  final longest = s.runs.fold(0.0, (a, r) => r.meters > a ? r.meters : a) / 1000;
  final litres = s.water.values.fold(0, (a, v) => a + v) / 1000;
  final deeds = s.good.values.fold(0, (a, v) => a + v);
  List<Achievement> tier(String key, String emoji, String unit, num value, List<int> steps) => [
        for (final n in steps)
          Achievement('$key$n', emoji, value, n, label: '$emoji $n $unit', cond: 'c_$key', unit: unit)
      ];
  Achievement secret(String id, String emoji, String label, bool Function(Run) test) =>
      Achievement(id, emoji, s.runs.any(test) ? 1 : 0, 1, label: label, secret: true);
  String two(Run r) => (r.meters / 1000).toStringAsFixed(2);
  return [
    for (final e in {...kindness, 'coffee': '☕', ...secrets}.entries)
      Achievement(e.key, e.value, s.badges[e.key] ?? 0, 1,
          cond: kindness.containsKey(e.key) ? e.key : (e.key == 'coffee' ? 'coffee' : null),
          secret: secrets.containsKey(e.key)),
    ...tier('km', '🌍', 'km', km, [1, 5, 10, 25, 50, 100, 250, 500, 1000]),
    ...tier('runs', '👣', '×', s.runs.length, [1, 5, 10, 25, 50, 100]),
    ...tier('streak', '🔥', '📅', _bestStreak(s.runs), [3, 7, 14, 30, 100]),
    ...tier('long', '🚀', 'km', longest, [3, 5, 10, 21, 42]),
    ...tier('water', '💧', 'L', litres, [5, 25, 50, 100]),
    ...tier('deeds', '💚', '×', deeds, [5, 15, 50]),
    secret('exact', '🎯', '5.00 / 10.00', (r) => two(r) == '5.00' || two(r) == '10.00'),
    secret('palin', '🔄', '4.44', (r) => const ['1.11', '2.22', '3.33', '4.44'].contains(two(r))),
    secret('cinder', '👠', '23:59', (r) => r.date.hour == 23 && r.date.minute == 59),
  ];
}
