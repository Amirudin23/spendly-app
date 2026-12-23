import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/date_range_limits.dart';
import '../../../core/utils/date_range_utils.dart';
import '../../../core/utils/date_utils.dart';
import '../../../core/widgets/confirm_dialog.dart';
import 'transaction_provider.dart';

Future<DateTimeRange?> showTransactionDateRangePicker(
  BuildContext context, {
  DateTimeRange? initialRange,
}) async {
  var initial =
      initialRange ?? _currentRange(context.read<TransactionProvider>());
  while (true) {
    if (!context.mounted) return null;
    final selected = await _pickRange(context, initial);
    if (!context.mounted || selected == null) return null;
    final validation = validateRange(selected);
    if (validation.status == RangeStatus.valid) return normalizeRange(selected);
    if (validation.status == RangeStatus.reversed) return null;

    final limit = validation.maxRangeEnd;
    final retry = await showDialog<bool>(
      context: context,
      builder: (_) => ConfirmDialog(
        title: 'Rentang terlalu panjang',
        message:
            'Rentang tanggal maksimal $maxRangeMonths bulan. '
            'Jika mulai dari ${formatRangeDate(selected.start)}, '
            'pilih sampai paling jauh ${formatRangeDate(limit)}.',
        confirmLabel: 'Pilih ulang',
      ),
    );
    if (retry != true) return null;
    initial = DateTimeRange(start: selected.start, end: limit);
  }
}

Future<DateTimeRange?> _pickRange(BuildContext context, DateTimeRange initial) {
  return showDateRangePicker(
    context: context,
    firstDate: firstRangeDate,
    lastDate: lastRangeDate,
    initialDateRange: DateTimeRange(
      start: _withinCalendar(initial.start),
      end: _withinCalendar(initial.end),
    ),
    initialEntryMode: DatePickerEntryMode.calendarOnly,
    helpText: 'Pilih rentang tanggal (maks. $maxRangeMonths bulan)',
    cancelText: 'Batal',
    confirmText: 'Terapkan',
    saveText: 'Terapkan',
  );
}

DateTimeRange _currentRange(TransactionProvider provider) =>
    provider.dateRange ??
    DateTimeRange(
      start: startOfMonth(provider.selectedMonth),
      end: endOfMonth(provider.selectedMonth),
    );

DateTime _withinCalendar(DateTime date) {
  if (date.isBefore(firstRangeDate)) return firstRangeDate;
  if (date.isAfter(lastRangeDate)) return lastRangeDate;
  return date;
}
