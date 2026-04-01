import 'package:intl/intl.dart';

class AppDateUtils {
  AppDateUtils._();

  static String formatShortDate(DateTime date) => '${date.month}/${date.day}';

  static String formatMediumDate(DateTime date) =>
      DateFormat('yyyy/MM/dd').format(date);

  static String formatFullDate(DateTime date) =>
      DateFormat('yyyy年M月d日', 'zh_CN').format(date);

  static String formatFullDateEN(DateTime date) =>
      DateFormat('MMMM d, yyyy', 'en_US').format(date);

  static bool isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}
