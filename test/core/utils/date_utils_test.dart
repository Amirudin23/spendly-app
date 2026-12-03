import 'package:finance_app/core/utils/date_utils.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('month boundary helpers', () {
    test('returns the first and last day of the selected month', () {
      final date = DateTime(2026, 12, 17, 14, 30);

      expect(startOfMonth(date), DateTime(2026, 12));
      expect(endOfMonth(date), DateTime(2026, 12, 31));
      expect(startOfNextMonth(date), DateTime(2027, 1));
    });

    test('handles a year change when calculating next month', () {
      final date = DateTime(2026, 12, 31, 23, 59);

      expect(startOfNextMonth(date), DateTime(2027, 1));
      expect(startOfMonth(startOfNextMonth(date)), DateTime(2027, 1));
    });
  });
}
