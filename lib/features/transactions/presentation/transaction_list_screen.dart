import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_icons.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/widgets/amount_text.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/error_state.dart';
import '../../../core/widgets/loading_indicator.dart';
import '../../../core/widgets/month_selector.dart';
import '../../categories/presentation/category_provider.dart';
import '../data/daily_transaction_group.dart';
import '../data/transaction_model.dart';
import 'transaction_form_screen.dart';
import 'transaction_provider.dart';
import 'transaction_tile.dart';

class TransactionListScreen extends StatelessWidget {
  const TransactionListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TransactionProvider>();
    final Widget content;

    if (provider.isLoading) {
      content = const LoadingIndicator();
    } else if (provider.errorMessage case final error?) {
      content = ErrorState(
        message: error,
        onRetry: context.read<TransactionProvider>().reload,
      );
    } else if (provider.dailyGroups.isEmpty) {
      content = const EmptyState(
        message: 'Belum ada transaksi bulan ini',
        description: 'Mulai catat pemasukan dan pengeluaranmu.',
        iconAsset: AppIcons.emptyTransaction,
        showPanel: true,
      );
    } else {
      final groups = provider.dailyGroups;
      content = ListView.builder(
        padding: const EdgeInsets.only(
          bottom: AppSpacing.floatingActionListPadding,
        ),
        itemCount: groups.length,
        itemBuilder: (context, index) {
          final group = groups[index];
          return Card(
            margin: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.xs,
            ),
            child: Column(
              children: [
                _DailyTransactionHeader(group: group),
                for (var index = 0; index < group.transactions.length; index++)
                  Column(
                    children: [
                      if (index > 0)
                        const Divider(height: 1, indent: 72, endIndent: 16),
                      TransactionTile(
                        transaction: group.transactions[index],
                        onTap: () => _openTransactionForm(
                          context,
                          transaction: group.transactions[index],
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          );
        },
      );
    }

    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openTransactionForm(context),
        tooltip: 'Tambah transaksi',
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Theme.of(context).colorScheme.onPrimary,
        shape: const CircleBorder(),
        child: const Icon(Icons.add_rounded),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
              child: MonthSelector(
                month: provider.selectedMonth,
                onMonthChanged: provider.changeMonth,
              ),
            ),
            Expanded(child: content),
          ],
        ),
      ),
    );
  }

  Future<void> _openTransactionForm(
    BuildContext context, {
    Transaction? transaction,
  }) async {
    final categoryProvider = context.read<CategoryProvider>();
    final transactionProvider = context.read<TransactionProvider>();

    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => MultiProvider(
          providers: [
            ChangeNotifierProvider<CategoryProvider>.value(
              value: categoryProvider,
            ),
            ChangeNotifierProvider<TransactionProvider>.value(
              value: transactionProvider,
            ),
          ],
          child: TransactionFormScreen(transaction: transaction),
        ),
      ),
    );
  }
}

class _DailyTransactionHeader extends StatelessWidget {
  const _DailyTransactionHeader({required this.group});

  final DailyTransactionGroup group;

  @override
  Widget build(BuildContext context) {
    final total = group.netTotal;
    final prefix = total > 0
        ? '+ '
        : total < 0
        ? '− '
        : '';

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.xs,
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              formatDateWithWeekdayIndonesian(group.date),
              style: Theme.of(context).textTheme.titleSmall,
            ),
          ),
          AmountText(
            amount: total.abs(),
            isIncome: total >= 0,
            prefix: prefix,
            style: Theme.of(context).textTheme.labelLarge,
          ),
        ],
      ),
    );
  }
}
