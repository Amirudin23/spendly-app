import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/amount_text.dart';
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
      title: Text(transaction.categoryName),
      subtitle: description.isEmpty ? null : Text(description),
      trailing: AmountText(
        amount: transaction.amount,
        isIncome: isIncome,
        prefix: isIncome ? '+ ' : '− ',
        style: Theme.of(context).textTheme.bodyMedium,
      ),
    );
  }
}
