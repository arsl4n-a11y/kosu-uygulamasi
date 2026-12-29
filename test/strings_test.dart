import 'package:flutter_test/flutter_test.dart';
import 'package:stride_smile/core/l10n/strings.dart';

void main() {
  test('10 complete languages', () {
    expect(supportedLocales.length, 10);
    expect(translationsComplete(), isTrue);
  });
}
