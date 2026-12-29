import 'package:flutter_test/flutter_test.dart';
import 'package:stride_smile/core/l10n/strings.dart';

void main() {
  test('13 complete languages', () {
    expect(supportedLocales.length, 13);
    expect(translationsComplete(), isTrue);
  });
}
