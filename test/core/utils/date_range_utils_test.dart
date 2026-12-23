import 'package:finance_app/core/utils/date_range_utils.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart' show DateTimeRange;

void main() {
  setUpAll(() => initializeDateFormatting('id_ID'));

  test('normalizes both instants to local midnight', () {
    final range = normalizeRange(
      DateTimeRange(
        start: DateTime(2026, 9, 1, 0, 15).toUtc(),
        end: DateTime(2026, 12, 31, 23, 59).toUtc(),
      ),
    );
    expect(range.start, DateTime(2026, 9, 1));
    expect(range.end, DateTime(2026, 12, 31));
  });

  for (final (start, limit) in [
    (DateTime(2026, 9, 1), DateTime(2026, 12, 31)),
    (DateTime(2026, 9, 15), DateTime(2027, 1, 14)),
    (DateTime(2026, 10, 31), DateTime(2027, 2, 27)),
    (DateTime(2027, 10, 31), DateTime(2028, 2, 28)),
  ]) {
    test('accepts through $limit and rejects the next day for $start', () {
      expect(maxRangeEnd(start), limit);
      final lastMinute = DateTime(limit.year, limit.month, limit.day, 23, 59);
      final nextDay = DateTime(limit.year, limit.month, limit.day + 1);
      expect(validateRange(DateTimeRange(start: start, end: lastMinute)), (
        status: RangeStatus.valid,
        maxRangeEnd: limit,
      ));
      expect(validateRange(DateTimeRange(start: start, end: nextDay)), (
        status: RangeStatus.tooLong,
        maxRangeEnd: limit,
      ));
    });
  }

  test('rejects reversed input before constructing a normalized range', () {
    expect(validateRange(_ReversedRange()).status, RangeStatus.reversed);
  });

  test('includes the last day through midnight of the next year', () {
    final bounds = rangeQueryBounds(
      DateTimeRange(
        start: DateTime(2026, 9, 1, 12),
        end: DateTime(2026, 12, 31, 16),
      ),
    );
    expect(bounds.start, DateTime(2026, 9, 1));
    expect(bounds.endExclusive, DateTime(2027));
  });

  test('allows a single day and displays it once', () {
    final day = DateTime(2026, 12, 8);
    final range = DateTimeRange(start: day, end: day);
    expect(validateRange(range).status, RangeStatus.valid);
    expect(rangeQueryBounds(range).endExclusive, DateTime(2026, 12, 9));
    expect(formatRangeLabel(range), '8 Des 2026');
  });

  test('displays the shared year once', () {
    final range = DateTimeRange(
      start: DateTime(2026, 9, 1),
      end: DateTime(2026, 12, 31),
    );
    expect(formatRangeLabel(range), '1 Sep – 31 Des 2026');
  });

  test('displays both years across New Year', () {
    final range = DateTimeRange(
      start: DateTime(2026, 12, 28),
      end: DateTime(2027, 1, 5),
    );
    expect(formatRangeLabel(range), '28 Des 2026 – 5 Jan 2027');
  });
}

// The regular DateTimeRange constructor asserts the order in debug mode.
class _ReversedRange extends Fake implements DateTimeRange {
  @override
  DateTime get start => DateTime(2026, 12, 9);

  @override
  DateTime get end => DateTime(2026, 12, 8);
}
