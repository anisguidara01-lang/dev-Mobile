import 'package:flutter_test/flutter_test.dart';
import 'package:masrouf/core/currency.dart';

void main() {
  test('parses TND as exact integer millimes', () {
    expect(parseTnd('12.345'), 12345);
    expect(parseTnd('12,3'), 12300);
  });

  test('rejects more than three decimal places and zero', () {
    expect(() => parseTnd('1.2345'), throwsFormatException);
    expect(() => parseTnd('0'), throwsFormatException);
  });
}
