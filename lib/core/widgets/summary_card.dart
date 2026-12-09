import 'package:material_ui/material_ui.dart';

import '../theme/app_spacing.dart';
import '../theme/app_theme.dart';
import 'app_svg_icon.dart';
import 'amount_text.dart';

class SummaryCard extends StatelessWidget {
  const SummaryCard({
    required this.iconAsset,
    required this.label,
    required this.amount,
    required this.isIncome,
    super.key,
  });

  final String iconAsset;
  final String label;
  final int amount;
  final bool isIncome;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.extension<AppColors>()!;
    final amountColor = isIncome ? colors.income : colors.expense;
    final containerColor = isIncome
        ? colors.incomeContainer
        : colors.expenseContainer;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              radius: AppSpacing.summaryIconRadius,
              backgroundColor: containerColor,
              child: AppSvgIcon(asset: iconAsset, size: 18, color: amountColor),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(label, style: theme.textTheme.labelMedium),
            const SizedBox(height: AppSpacing.xs),
            AmountText(
              amount: amount,
              isIncome: isIncome,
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
