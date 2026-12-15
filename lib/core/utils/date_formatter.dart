import 'package:intl/intl.dart';

final DateFormat _indonesianDateFormat = DateFormat('d MMMM yyyy', 'id_ID');
final DateFormat _indonesianMonthYearFormat = DateFormat('MMMM yyyy', 'id_ID');
final DateFormat _indonesianDateWithWeekdayFormat = DateFormat(
  'EEEE, d MMMM yyyy',
  'id_ID',
);

String formatDateIndonesian(DateTime date) =>
    _indonesianDateFormat.format(date);

String formatMonthYearIndonesian(DateTime date) =>
    _indonesianMonthYearFormat.format(date);

String formatDateWithWeekdayIndonesian(DateTime date) =>
    _indonesianDateWithWeekdayFormat.format(date);
