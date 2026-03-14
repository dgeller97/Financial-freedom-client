import 'package:intl/intl.dart';

class AppDateFormatter {
  static String short(DateTime value) => DateFormat.yMMMd().format(value);

  static String monthYear(DateTime value) => DateFormat.yMMMM().format(value);
}
