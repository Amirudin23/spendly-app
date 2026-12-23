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
import '../../categories/data/category_utils.dart';
import '../../categories/presentation/category_provider.dart';
import '../data/daily_transaction_group.dart';
import '../data/transaction_filter.dart';
import '../data/transaction_filter_summary.dart';
import '../data/transaction_model.dart';
import '../data/transaction_filter_utils.dart';
import 'category_filter_sheet.dart';
import 'date_range_bar.dart';
import 'transaction_date_range_picker.dart';
import 'transaction_form_screen.dart';
import 'transaction_provider.dart';
import 'transaction_search_field.dart';
import 'transaction_tile.dart';

class TransactionListScreen extends StatefulWidget {
  const TransactionListScreen({super.key});

  @override
  State<TransactionListScreen> createState() => _TransactionListScreenState();
}

class _TransactionListScreenState extends State<TransactionListScreen> {
  late bool _isSearchOpen;

  @override
  void initState() {
    super.initState();
    _isSearchOpen = context.read<TransactionProvider>().filter.hasKeyword;
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TransactionProvider>();
    final categoryProvider = context.watch<CategoryProvider>();
    final Widget? status;
    final filteredGroups = provider.filteredDailyGroups;
    final range = provider.dateRange;
    final showSummary =
        !provider.isActiveLoading &&
        provider.activeErrorMessage == null &&
        (range != null ||
            (provider.filter.isActive && filteredGroups.isNotEmpty));

    if (provider.isActiveLoading) {
      status = const LoadingIndicator();
    } else if (provider.activeErrorMessage case final error?) {
      status = ErrorState(
        message: error,
        onRetry: context.read<TransactionProvider>().reloadActive,
      );
    } else if (range != null && provider.activeTransactions.isEmpty) {
      status = EmptyState(
        message: 'Belum ada transaksi pada rentang ini',
        description: 'Coba pilih tanggal lain.',
        iconAsset: AppIcons.emptyTransaction,
        showPanel: true,
        action: FilledButton(
          onPressed: _openDateRange,
          child: const Text('Ubah tanggal'),
        ),
      );
    } else if (provider.activeTransactions.isEmpty) {
      status = const EmptyState(
        message: 'Belum ada transaksi bulan ini',
        description: 'Mulai catat pemasukan dan pengeluaranmu.',
        iconAsset: AppIcons.emptyTransaction,
        showPanel: true,
      );
    } else if (filteredGroups.isEmpty) {
      status = EmptyState(
        message: 'Tidak ada transaksi yang cocok',
        description: 'Coba ubah kata kunci atau filter kategorimu.',
        iconAsset: AppIcons.emptyTransaction,
        showPanel: true,
        action: FilledButton(
          onPressed: _resetFilters,
          child: const Text('Reset'),
        ),
      );
    } else {
      status = null;
    }

    final summary = showSummary
        ? _FilteredTransactionSummaryCard(summary: provider.filteredSummary)
        : null;
    final content = status != null && summary == null
        ? status
        : CustomScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            slivers: [
              if (summary != null) SliverToBoxAdapter(child: summary),
              if (status != null)
                SliverToBoxAdapter(child: status)
              else
                SliverList.builder(
                  itemCount: filteredGroups.length,
                  itemBuilder: (context, index) => _DailyTransactionCard(
                    group: filteredGroups[index],
                    onEdit: (transaction) =>
                        _openTransactionForm(context, transaction: transaction),
                  ),
                ),
              const SliverToBoxAdapter(
                child: SizedBox(height: AppSpacing.floatingActionListPadding),
              ),
            ],
          );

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
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Transaksi',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Pilih rentang tanggal',
                    color: range == null
                        ? null
                        : Theme.of(context).colorScheme.primary,
                    onPressed: _openDateRange,
                    icon: const Icon(Icons.calendar_month_rounded),
                  ),
                  IconButton(
                    tooltip: 'Cari transaksi',
                    color: _isSearchOpen
                        ? Theme.of(context).colorScheme.primary
                        : null,
                    onPressed: _toggleSearch,
                    icon: const Icon(Icons.search_rounded),
                  ),
                  Semantics(
                    label: provider.filter.hasCategoryFilter
                        ? 'Filter kategori, ${provider.filter.categoryIds.length} dipilih'
                        : 'Filter kategori',
                    child: IconButton(
                      tooltip: 'Filter kategori',
                      onPressed: categoryProvider.isLoading
                          ? null
                          : _openCategoryFilter,
                      icon: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          const Icon(Icons.filter_list_rounded),
                          if (provider.filter.hasCategoryFilter)
                            Positioned(
                              top: AppSpacing.xs,
                              right: AppSpacing.xs,
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .secondary,
                                  shape: BoxShape.circle,
                                ),
                                child: const SizedBox.square(
                                  dimension: AppSpacing.filterBadgeSize,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
              child: range == null
                  ? MonthSelector(
                      month: provider.selectedMonth,
                      onMonthChanged: provider.changeMonth,
                    )
                  : DateRangeBar(
                      range: range,
                      onEdit: _openDateRange,
                      onClear: provider.clearDateRange,
                    ),
            ),
            AnimatedSize(
              duration: const Duration(milliseconds: 160),
              curve: Curves.easeInOut,
              child: _isSearchOpen
                  ? Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.lg,
                        0,
                        AppSpacing.lg,
                        AppSpacing.md,
                      ),
                      child: TransactionSearchField(
                        month: range == null ? provider.selectedMonth : null,
                        keyword: provider.filter.keyword,
                        onChanged: context
                            .read<TransactionProvider>()
                            .setKeyword,
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
            if (provider.filter.isActive)
              _FilterConditionBar(
                filter: provider.filter,
                onReset: _resetFilters,
              ),
            Expanded(child: content),
          ],
        ),
      ),
    );
  }

  Future<void> _openDateRange() async {
    FocusScope.of(context).unfocus();
    final selected = await showTransactionDateRangePicker(context);
    if (!mounted || selected == null) return;
    context.read<TransactionProvider>().applyDateRange(selected);
  }

  void _toggleSearch() {
    setState(() => _isSearchOpen = !_isSearchOpen);
    if (!_isSearchOpen) {
      context.read<TransactionProvider>().setKeyword('');
    }
  }

  void _resetFilters() {
    context.read<TransactionProvider>().clearAll();
    if (_isSearchOpen) setState(() => _isSearchOpen = false);
    FocusScope.of(context).unfocus();
  }

  Future<void> _openCategoryFilter() async {
    final transactionProvider = context.read<TransactionProvider>();
    final categoryProvider = context.read<CategoryProvider>();
    if (categoryProvider.isLoading) return;

    final options = buildFilterOptions(
      masterCategories: mergeDefaultAndCustomCategories(
        categoryProvider.categories.where((category) => !category.isDefault),
      ),
      sourceTransactions: transactionProvider.activeTransactions,
    );
    final selectedCategoryIds = await showCategoryFilterSheet(
      context: context,
      options: options,
      selectedCategoryIds: transactionProvider.filter.categoryIds,
    );
    if (!mounted || selectedCategoryIds == null) return;
    transactionProvider.applyCategories(selectedCategoryIds);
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

class _DailyTransactionCard extends StatelessWidget {
  const _DailyTransactionCard({required this.group, required this.onEdit});

  final DailyTransactionGroup group;
  final ValueChanged<Transaction> onEdit;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.xs,
      ),
      child: Column(
        children: [
          _DailyTransactionHeader(group: group),
          for (final (index, transaction) in group.transactions.indexed) ...[
            if (index > 0)
              const Divider(
                height: 1,
                indent: AppSpacing.transactionDividerIndent,
                endIndent: AppSpacing.lg,
              ),
            TransactionTile(
              transaction: transaction,
              onTap: () => onEdit(transaction),
            ),
          ],
        ],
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

class _FilterConditionBar extends StatelessWidget {
  const _FilterConditionBar({required this.filter, required this.onReset});

  final TransactionFilter filter;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    final conditions = <String>[
      if (filter.hasKeyword) '"${filter.keyword.trim()}"',
      if (filter.hasCategoryFilter) '${filter.categoryIds.length} kategori',
    ];

    return Padding(
      padding: const EdgeInsets.only(left: AppSpacing.lg, right: AppSpacing.sm),
      child: Row(
        children: [
          Expanded(
            child: Text(
              conditions.join(' · '),
              style: Theme.of(context).textTheme.bodySmall,
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            ),
          ),
          TextButton(onPressed: onReset, child: const Text('Reset')),
        ],
      ),
    );
  }
}

class _FilteredTransactionSummaryCard extends StatelessWidget {
  const _FilteredTransactionSummaryCard({required this.summary});

  final TransactionFilterSummary summary;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Card(
      margin: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.xs,
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${summary.transactionCount} transaksi',
              style: textTheme.labelLarge,
            ),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Pemasukan', style: textTheme.labelMedium),
                      AmountText(
                        amount: summary.totalIncome,
                        isIncome: true,
                        style: textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Pengeluaran', style: textTheme.labelMedium),
                      AmountText(
                        amount: summary.totalExpense,
                        isIncome: false,
                        style: textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
