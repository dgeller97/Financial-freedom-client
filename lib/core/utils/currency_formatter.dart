import 'package:intl/intl.dart';

class CurrencyFormatter {
  static String format(int cents, {String currencyCode = 'USD'}) {
    final amount = cents / 100;
    return NumberFormat.currency(
      name: currencyCode,
      symbol: '\$',
    ).format(amount);
  }
}
