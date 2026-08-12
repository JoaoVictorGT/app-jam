import 'package:intl/intl.dart';

class DateTimeFormat {
  DateTimeFormat._();

  static String date(DateTime date, String locale) {
    return DateFormat.yMd(locale).format(date);
  }

  static String dateAndTime(DateTime date, String time, String locale) {
    return '${DateTimeFormat.date(date, locale)} · $time';
  }
}
