import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/amount_text.dart';
import '../../../core/widgets/category_avatar.dart';
import '../data/transaction_model.dart';

class TransactionTile extends StatelessWidget {
  const TransactionTile({required this.transaction, this.onTap, super.key});

  final Transaction transaction;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final isIncome = transaction.type == 'income';
    final description = transaction.description.trim();

    return ListTile(
      onTap: onTap,
      leading: CategoryAvatar(
        categoryId: transaction.categoryId,
        categoryName: transaction.categoryName,
      ),
      title: Text(transaction.categoryName),
      subtitle: description.isEmpty ? null : Text(description),
      minTileHeight: AppSpacing.touchTarget,
      trailing: AmountText(
        amount: transaction.amount,
        isIncome: isIncome,
        prefix: isIncome ? '+ ' : '− ',
        style: Theme.of(context).textTheme.bodyMedium,
      ),
    );
  }
}
