import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/date_range_utils.dart';

class DateRangeBar extends StatelessWidget {
  const DateRangeBar({
    required this.range,
    required this.onEdit,
    required this.onClear,
    super.key,
  });

  final DateTimeRange range;
  final VoidCallback onEdit;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final label = formatRangeLabel(range);
    return Stack(
      alignment: Alignment.center,
      children: [
        Container(
          height: AppSpacing.dateRangeBarHeight,
          decoration: ShapeDecoration(
            color: theme.colorScheme.surfaceContainerLow,
            shape: const StadiumBorder(),
          ),
        ),
        Row(
          children: [
            Expanded(
              child: InkWell(
                customBorder: const StadiumBorder(),
                onTap: onEdit,
                child: Row(
                  children: [
                    const SizedBox.square(
                      dimension: AppSpacing.touchTarget,
                      child: Icon(Icons.calendar_month_rounded),
                    ),
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(label, style: theme.textTheme.titleMedium),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            IconButton(
              tooltip: 'Kembali ke tampilan bulanan',
              onPressed: onClear,
              icon: const Icon(Icons.close_rounded),
            ),
          ],
        ),
      ],
    );
  }
}
