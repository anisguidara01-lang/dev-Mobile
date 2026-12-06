import 'package:intl/intl.dart';

String formatTnd(int milli, String locale) => NumberFormat.currency(
      locale: locale,
      name: 'TND',
      symbol: 'DT',
      decimalDigits: 3,
    ).format(milli / 1000);

int parseTnd(String input) {
  final normalized = input.trim().replaceAll(',', '.');
  final match = RegExp(r'^(\d+)(?:\.(\d{1,3}))?$').firstMatch(normalized);
  if (match == null) throw const FormatException('Enter a positive amount with at most three decimals.');
  final whole = int.parse(match.group(1)!);
  final fraction = (match.group(2) ?? '').padRight(3, '0');
  final milli = whole * 1000 + (fraction.isEmpty ? 0 : int.parse(fraction));
  if (milli <= 0) throw const FormatException('Enter a positive amount.');
  return milli;
}
