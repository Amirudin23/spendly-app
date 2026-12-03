import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

class MonthSelector extends StatelessWidget {
  const MonthSelector({
    required this.month,
    required this.onMonthChanged,
    super.key,
  });

  final DateTime month;
  final ValueChanged<DateTime> onMonthChanged;

  @override
  Widget build(BuildContext context) {
    final label = DateFormat('MMMM yyyy', 'id_ID').format(month);

    return Row(
      children: [
        IconButton(
          tooltip: 'Bulan sebelumnya',
          onPressed: () => onMonthChanged(_shiftMonth(month, -1)),
          icon: const Icon(Icons.chevron_left),
        ),
        Expanded(
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        IconButton(
          tooltip: 'Bulan berikutnya',
          onPressed: () => onMonthChanged(_shiftMonth(month, 1)),
          icon: const Icon(Icons.chevron_right),
        ),
      ],
    );
  }
}

DateTime _shiftMonth(DateTime month, int offset) =>
    DateTime(month.year, month.month + offset);
