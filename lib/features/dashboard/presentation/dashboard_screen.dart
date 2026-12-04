import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/widgets/amount_text.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/error_state.dart';
import '../../../core/widgets/loading_indicator.dart';
import '../../../core/widgets/month_selector.dart';
import '../data/dashboard_aggregation.dart';
import '../data/dashboard_summary.dart';
import 'dashboard_provider.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  String _selectedType = dashboardExpenseType;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DashboardProvider>();
    final Widget content;

    if (provider.isLoading) {
      content = const LoadingIndicator();
    } else if (provider.errorMessage case final error?) {
      content = ErrorState(
        message: error,
        onRetry: context.read<DashboardProvider>().reload,
      );
    } else if (provider.summary.categoryTotals.isEmpty) {
      content = const EmptyState(
        message: 'Belum ada transaksi pada bulan ini.',
      );
    } else {
      content = _DashboardContent(
        summary: provider.summary,
        selectedType: _selectedType,
        onTypeChanged: (type) => setState(() => _selectedType = type),
      );
    }

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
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
}

class _DashboardContent extends StatelessWidget {
  const _DashboardContent({
    required this.summary,
    required this.selectedType,
    required this.onTypeChanged,
  });

  final DashboardSummary summary;
  final String selectedType;
  final ValueChanged<String> onTypeChanged;

  @override
  Widget build(BuildContext context) {
    final categoryTotals = summary.totalsForType(selectedType);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        _SummaryCards(summary: summary),
        const SizedBox(height: 24),
        Text('Rincian per kategori', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 12),
        SegmentedButton<String>(
          segments: const [
            ButtonSegment<String>(
              value: dashboardExpenseType,
              label: Text('Pengeluaran'),
              icon: Icon(Icons.arrow_upward),
            ),
            ButtonSegment<String>(
              value: dashboardIncomeType,
              label: Text('Pemasukan'),
              icon: Icon(Icons.arrow_downward),
            ),
          ],
          selected: {selectedType},
          onSelectionChanged: (selection) {
            if (selection.isNotEmpty) onTypeChanged(selection.first);
          },
        ),
        const SizedBox(height: 8),
        if (categoryTotals.isEmpty)
          EmptyState(
            message: selectedType == dashboardExpenseType
                ? 'Belum ada pengeluaran bulan ini.'
                : 'Belum ada pemasukan bulan ini.',
            icon: Icons.pie_chart_outline,
          )
        else
          for (final category in categoryTotals)
            _CategorySummaryTile(
              category: category,
              isIncome: selectedType == dashboardIncomeType,
            ),
      ],
    );
  }
}

class _SummaryCards extends StatelessWidget {
  const _SummaryCards({required this.summary});

  final DashboardSummary summary;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final financeColors = theme.extension<FinanceColors>();
    final balanceColor = summary.balance < 0
        ? financeColors?.expense ?? theme.colorScheme.error
        : theme.colorScheme.primary;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: _SummaryCard(
            title: 'Pemasukan',
            amount: summary.totalIncome,
            amountColor: financeColors?.income ?? theme.colorScheme.primary,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _SummaryCard(
            title: 'Pengeluaran',
            amount: summary.totalExpense,
            amountColor: financeColors?.expense ?? theme.colorScheme.error,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _SummaryCard(
            title: 'Saldo',
            amount: summary.balance.abs(),
            amountColor: balanceColor,
            prefix: summary.balance < 0 ? '− ' : '',
          ),
        ),
      ],
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.title,
    required this.amount,
    required this.amountColor,
    this.prefix = '',
  });

  final String title;
  final int amount;
  final Color amountColor;
  final String prefix;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: theme.textTheme.labelMedium),
            const SizedBox(height: 8),
            Text(
              '$prefix${formatRupiah(amount)}',
              style: theme.textTheme.titleSmall?.copyWith(
                color: amountColor,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategorySummaryTile extends StatelessWidget {
  const _CategorySummaryTile({
    required this.category,
    required this.isIncome,
  });

  final CategoryTransactionTotal category;
  final bool isIncome;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final percentageLabel = '${(category.percentage * 100).toStringAsFixed(1)}%';

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  category.categoryName,
                  style: theme.textTheme.bodyLarge,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              AmountText(
                amount: category.amount,
                isIncome: isIncome,
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: 48,
                child: Text(
                  percentageLabel,
                  textAlign: TextAlign.end,
                  style: theme.textTheme.bodySmall,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(value: category.percentage.clamp(0.0, 1.0)),
        ],
      ),
    );
  }
}
