import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class CategoryAvatar extends StatelessWidget {
  const CategoryAvatar({
    required this.categoryName,
    required this.isIncome,
    this.radius = 20,
    super.key,
  });

  final String categoryName;
  final bool isIncome;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.extension<AppColors>()!;
    final color = isIncome ? colors.income : colors.expense;
    final background = isIncome
        ? colors.incomeContainer
        : colors.expenseContainer;
    final firstCharacter = categoryName.trim().isEmpty
        ? '?'
        : String.fromCharCode(categoryName.trim().runes.first).toUpperCase();

    return CircleAvatar(
      radius: radius,
      backgroundColor: background,
      child: Text(
        firstCharacter,
        style: theme.textTheme.titleSmall?.copyWith(
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
