import 'package:flutter/material.dart';
import '../../core/data/store.dart';
import '../../core/l10n/strings.dart';
import '../cat.dart';

class StreakCalendar extends StatelessWidget {
  const StreakCalendar(this.store, {super.key});
  final Store store;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final color = Theme.of(context).colorScheme.primary;
    final names = MaterialLocalizations.of(context).narrowWeekdays; // Sunday first
    final lead = DateTime(now.year, now.month).weekday - 1;
    final length = DateTime(now.year, now.month + 1, 0).day;
    bool active(DateTime d) => !d.isAfter(now) && dayState(store.runs, d) != DayState.none;
    Widget dot(bool show, Color c) => show ? Icon(Icons.circle, size: 5, color: c) : const SizedBox.shrink();
    return Column(children: [
      Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        SizedBox(
          width: 96,
          height: 96,
          child: Stack(alignment: Alignment.center, children: [
            SizedBox.expand(child: CircularProgressIndicator(value: now.weekday / 7, strokeWidth: 7, color: color)),
            CustomPaint(size: const Size(64, 64), painter: CatPainter(0)),
          ]),
        ),
        const SizedBox(width: 16),
        Flexible(
          child: Text(context.t('streakN', n: streak(store.runs, now)),
              style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900)),
        ),
      ]),
      if (dayState(store.runs, dayOf(now)) == DayState.none)
        Card(child: ListTile(leading: const Text('⚡'), title: Text(context.t('stepToday')))),
      GridView.count(
        crossAxisCount: 7,
        childAspectRatio: 1.15,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        children: [
          for (var i = 0; i < 7; i++) Center(child: Text(names[(i + 1) % 7])),
          for (var i = 0; i < lead; i++) const SizedBox.shrink(),
          for (var d = 1; d <= length; d++)
            Builder(builder: (_) {
              final day = DateTime(now.year, now.month, d);
              final key = day.toIso8601String();
              final on = active(day);
              final left = day.weekday != 1 && active(daysAgo(day, 1));
              final right = day.weekday != 7 && active(daysAgo(day, -1));
              return Container(
                margin: EdgeInsets.only(top: 6, bottom: 6, left: left ? 0 : 4, right: right ? 0 : 4),
                decoration: on
                    ? BoxDecoration(
                        gradient: LinearGradient(colors: [color.withOpacity(0.75), Colors.amber.withOpacity(0.55)]),
                        boxShadow: [BoxShadow(color: color.withOpacity(0.45), blurRadius: 8)],
                        borderRadius: BorderRadius.horizontal(
                          left: Radius.circular(left ? 0 : 20),
                          right: Radius.circular(right ? 0 : 20),
                        ),
                      )
                    : null,
                child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Text('$d'),
                  Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    dot(store.runs.any((r) => dayOf(r.date) == day), Colors.greenAccent),
                    dot((store.water[key] ?? 0) > 0, Colors.lightBlueAccent),
                    dot((store.good[key] ?? 0) > 0, Colors.pinkAccent),
                  ]),
                ]),
              );
            }),
        ],
      ),
    ]);
  }
}
