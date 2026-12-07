import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/amount_text.dart';
import '../../../core/widgets/category_avatar.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/error_state.dart';
import '../../../core/widgets/loading_indicator.dart';
import '../../../core/widgets/month_selector.dart';
import '../../../core/widgets/section_header.dart';
import '../../../core/widgets/summary_card.dart';
import '../../../core/widgets/user_avatar.dart';
import '../data/dashboard_aggregation.dart';
import '../data/dashboard_summary.dart';
import '../../settings/presentation/profile_provider.dart';
import 'dashboard_provider.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DashboardProvider>();
    final profile = context.watch<ProfileProvider>().profile;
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
      content = _DashboardContent(summary: provider.summary);
    }

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _DashboardHeader(
              displayName: profile.displayName,
              photoUrl: profile.photoUrl,
              photoBase64: profile.photoBase64,
            ),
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
}

class _DashboardHeader extends StatelessWidget {
  const _DashboardHeader({
    required this.displayName,
    required this.photoUrl,
    required this.photoBase64,
  });

  final String displayName;
  final String? photoUrl;
  final String? photoBase64;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final trimmedName = displayName.trim();
    final firstName = trimmedName.isEmpty
        ? ''
        : trimmedName.split(RegExp(r'\s+')).first;

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screenHorizontal,
        AppSpacing.md,
        AppSpacing.screenHorizontal,
        AppSpacing.xs,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  firstName.isEmpty ? 'Halo!' : 'Halo, $firstName',
                  style: theme.textTheme.titleLarge,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  'Ringkasan keuanganmu',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          UserAvatar(
            displayName: displayName,
            photoBase64: photoBase64,
            photoUrl: photoUrl,
            radius: 22,
          ),
        ],
      ),
    );
  }
}

class _DashboardContent extends StatelessWidget {
  const _DashboardContent({required this.summary});

  final DashboardSummary summary;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screenHorizontal,
        AppSpacing.sm,
        AppSpacing.screenHorizontal,
        AppSpacing.xl,
      ),
      children: [
        _SummaryCards(summary: summary),
        const SizedBox(height: AppSpacing.xl),
        const SectionHeader(title: 'Rincian per kategori'),
        const SizedBox(height: AppSpacing.md),
        for (var index = 0; index < summary.categoryTotals.length; index++)
          Column(
            children: [
              if (index > 0) const Divider(height: 1, indent: 56),
              _CategorySummaryTile(category: summary.categoryTotals[index]),
            ],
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
    return Column(
      children: [
        SummaryCard(
          icon: Icons.account_balance_wallet_outlined,
          label: 'Saldo bulan ini',
          amount: summary.balance.abs(),
          isHero: true,
          prefix: summary.balance < 0 ? '− ' : '',
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: SummaryCard(
                icon: Icons.south_rounded,
                label: 'Pemasukan',
                amount: summary.totalIncome,
                isIncome: true,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: SummaryCard(
                icon: Icons.north_rounded,
                label: 'Pengeluaran',
                amount: summary.totalExpense,
                isIncome: false,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _CategorySummaryTile extends StatelessWidget {
  const _CategorySummaryTile({required this.category});

  final CategoryTransactionTotal category;

  @override
  Widget build(BuildContext context) {
    final isIncome = category.type == dashboardIncomeType;

    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: CategoryAvatar(
        categoryName: category.categoryName,
        isIncome: isIncome,
      ),
      title: Text(category.categoryName),
      subtitle: Text(isIncome ? 'Pemasukan' : 'Pengeluaran'),
      trailing: AmountText(
        amount: category.amount,
        isIncome: isIncome,
        prefix: isIncome ? '+ ' : '− ',
        style: Theme.of(context).textTheme.bodyMedium,
      ),
    );
  }
}
