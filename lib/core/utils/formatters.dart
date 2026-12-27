import 'package:intl/intl.dart';

abstract class Formatters {
  static String date(DateTime value, String languageCode) =>
      DateFormat.yMMMd(languageCode).format(value);

  static String money(double amount, String currency, String languageCode) =>
      NumberFormat.simpleCurrency(locale: languageCode, name: currency)
          .format(amount);
}
