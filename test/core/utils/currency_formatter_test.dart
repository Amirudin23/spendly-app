import 'package:finance_app/core/utils/currency_formatter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('formatRupiah', () {
    test('formats rupiah with Indonesian thousands separators', () {
      expect(formatRupiah(1250000), 'Rp 1.250.000');
    });

    test('formats zero rupiah without decimal places', () {
      expect(formatRupiah(0), 'Rp 0');
    });
  });
}
