import 'package:material_ui/material_ui.dart';

import '../theme/app_spacing.dart';
import '../theme/app_theme.dart';
import 'amount_text.dart';

class SummaryCard extends StatelessWidget {
  const SummaryCard({
    required this.icon,
    required this.label,
    required this.amount,
    this.isIncome,
    this.color,
    this.isHero = false,
    this.prefix = '',
    super.key,
  });

  final IconData icon;
  final String label;
  final int amount;
  final bool? isIncome;
  final Color? color;
  final bool isHero;
  final String prefix;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.extension<AppColors>()!;
    final amountColor = isHero
        ? theme.colorScheme.onPrimary
        : color ??
              (isIncome == null
                  ? theme.colorScheme.primary
                  : isIncome!
                  ? colors.income
                  : colors.expense);
    final containerColor = isIncome == null
        ? theme.colorScheme.primaryContainer
        : isIncome!
        ? colors.incomeContainer
        : colors.expenseContainer;

    return Card(
      color: isHero ? theme.colorScheme.primary : null,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              radius: AppSpacing.summaryIconRadius,
              backgroundColor: isHero
                  ? theme.colorScheme.onPrimary.withValues(alpha: 0.12)
                  : containerColor,
              child: Icon(
                icon,
                size: 18,
                color: isHero ? theme.colorScheme.onPrimary : amountColor,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              label,
              style: theme.textTheme.labelMedium?.copyWith(
                color: isHero ? theme.colorScheme.onPrimary : null,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            AmountText(
              amount: amount,
              isIncome: isIncome ?? true,
              prefix: prefix,
              color: amountColor,
              style: theme.textTheme.titleSmall?.copyWith(
                color: amountColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
