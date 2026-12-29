import 'package:flutter_test/flutter_test.dart';
import 'package:stride_smile/core/data/store.dart';

void main() {
  test('rest day after a hard run keeps the streak', () {
    final runs = [
      Run(DateTime(2026, 3, 4, 9), 1200, 3000, []),
      Run(DateTime(2026, 3, 2, 9), 3600, 10000, []),
    ];
    expect(streak(runs, DateTime(2026, 3, 4, 20)), 3);
    expect(streak(runs, DateTime(2026, 3, 7)), 0);
  });

  test('backup survives a round trip', () {
    final a = Store()..runs.add(Run(DateTime(2026), 60, 100, [[1, 2, 3, 4, 5]]));
    final b = Store()..merge(a.export());
    expect(b.runs.single.meters, 100);
  });
}
