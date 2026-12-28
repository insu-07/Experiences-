import 'package:intl/intl.dart';

final _money = NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);
final _date = DateFormat('dd MMM yyyy');

String money(num value) => _money.format(value);
String shortDate(DateTime value) => _date.format(value);
String dateKey(DateTime value) => DateFormat('yyyy-MM-dd').format(value);
DateTime parseDate(Object? value) {
  if (value is DateTime) return value;
  return DateTime.tryParse(value?.toString() ?? '') ?? DateTime.now();
}
