import 'package:flutter/services.dart';

class RupiahInputFormatter extends TextInputFormatter {
  static final _nonDigitPattern = RegExp(r'[^0-9]');

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(_nonDigitPattern, '');
    if (digits.isEmpty) return const TextEditingValue();

    final selectionOffset = newValue.selection.baseOffset
        .clamp(0, newValue.text.length)
        .toInt();
    final digitsBeforeCursor = newValue.text
        .substring(0, selectionOffset)
        .replaceAll(_nonDigitPattern, '')
        .length;
    final formatted = _addThousandsSeparators(digits);
    final cursorOffset = _cursorOffsetAfterDigits(
      formatted,
      digitsBeforeCursor,
    );

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: cursorOffset),
    );
  }

  static String formatAmount(int amount) =>
      _addThousandsSeparators(amount.toString());

  static String _addThousandsSeparators(String digits) {
    final formatted = StringBuffer();
    for (var index = 0; index < digits.length; index++) {
      if (index > 0 && (digits.length - index) % 3 == 0) {
        formatted.write('.');
      }
      formatted.write(digits[index]);
    }
    return formatted.toString();
  }

  static int _cursorOffsetAfterDigits(String text, int digitCount) {
    if (digitCount == 0) return 0;

    var seenDigits = 0;
    for (var index = 0; index < text.length; index++) {
      if (text[index] == '.') continue;
      seenDigits++;
      if (seenDigits == digitCount) return index + 1;
    }
    return text.length;
  }
}
