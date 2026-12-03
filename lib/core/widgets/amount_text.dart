import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../utils/currency_formatter.dart';

class AmountText extends StatelessWidget {
  const AmountText({
    required this.amount,
    required this.isIncome,
    this.prefix = '',
    this.style,
    super.key,
  });

  final int amount;
  final bool isIncome;
  final String prefix;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final financeColors = theme.extension<FinanceColors>();
    final color = isIncome
        ? financeColors?.income ?? theme.colorScheme.primary
        : financeColors?.expense ?? theme.colorScheme.error;

    return Text(
      '$prefix${formatRupiah(amount)}',
      style: (style ?? theme.textTheme.bodyLarge)?.copyWith(color: color),
    );
  }
}
