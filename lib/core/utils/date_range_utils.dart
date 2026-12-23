import 'dart:math' show min;

import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart' show DateTimeRange;

import '../constants/date_range_limits.dart';
import 'date_utils.dart';

DateTimeRange normalizeRange(DateTimeRange range) => DateTimeRange(
  start: normalizeDate(range.start),
  end: normalizeDate(range.end),
);

DateTime maxRangeEnd(DateTime start) {
  final local = start.toLocal();
  final targetMonth = local.month + maxRangeMonths;
  final lastDay = DateTime(local.year, targetMonth + 1, 0).day;
  return DateTime(local.year, targetMonth, min(local.day, lastDay) - 1);
}

enum RangeStatus { valid, tooLong, reversed }

({RangeStatus status, DateTime maxRangeEnd}) validateRange(
  DateTimeRange range,
) {
  final limit = maxRangeEnd(range.start);
  if (range.start.isAfter(range.end)) {
    return (status: RangeStatus.reversed, maxRangeEnd: limit);
  }
  final tooLong = normalizeDate(range.end).isAfter(limit);
  return (
    status: tooLong ? RangeStatus.tooLong : RangeStatus.valid,
    maxRangeEnd: limit,
  );
}

({DateTime start, DateTime endExclusive}) rangeQueryBounds(
  DateTimeRange range,
) {
  final normalized = normalizeRange(range);
  final end = normalized.end;
  return (
    start: normalized.start,
    endExclusive: DateTime(end.year, end.month, end.day + 1),
  );
}

final _dayMonth = DateFormat('d MMM', 'id_ID');
final _shortDate = DateFormat('d MMM yyyy', 'id_ID');

String formatRangeDate(DateTime date) => _shortDate.format(date);

String formatRangeLabel(DateTimeRange range) {
  final DateTimeRange(:start, :end) = normalizeRange(range);
  final endLabel = formatRangeDate(end);
  if (start == end) return endLabel;
  final startFormat = start.year == end.year ? _dayMonth : _shortDate;
  return '${startFormat.format(start)} – $endLabel';
}
