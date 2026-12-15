import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_filter_chip.dart';
import '../../categories/data/category_model.dart';

Future<Set<String>?> showCategoryFilterSheet({
  required BuildContext context,
  required List<Category> options,
  required Set<String> selectedCategoryIds,
}) {
  return showModalBottomSheet<Set<String>>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => CategoryFilterSheet(
      options: options,
      selectedCategoryIds: selectedCategoryIds,
    ),
  );
}

class CategoryFilterSheet extends StatefulWidget {
  const CategoryFilterSheet({
    required this.options,
    required this.selectedCategoryIds,
    super.key,
  });

  final List<Category> options;
  final Set<String> selectedCategoryIds;

  @override
  State<CategoryFilterSheet> createState() => _CategoryFilterSheetState();
}

class _CategoryFilterSheetState extends State<CategoryFilterSheet> {
  late final Set<String> _draftCategoryIds = {...widget.selectedCategoryIds};

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final expenseCategories = widget.options
        .where((category) => category.type == 'expense')
        .toList(growable: false);
    final incomeCategories = widget.options
        .where((category) => category.type == 'income')
        .toList(growable: false);

    return FractionallySizedBox(
      heightFactor: 0.7,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.sm,
              AppSpacing.lg,
              AppSpacing.md,
            ),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Filter Kategori',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              children: [
                _CategoryFilterGroup(
                  title: 'Pengeluaran',
                  categories: expenseCategories,
                  selectedCategoryIds: _draftCategoryIds,
                  onCategoryChanged: _toggleCategory,
                ),
                if (expenseCategories.isNotEmpty && incomeCategories.isNotEmpty)
                  const SizedBox(height: AppSpacing.lg),
                _CategoryFilterGroup(
                  title: 'Pemasukan',
                  categories: incomeCategories,
                  selectedCategoryIds: _draftCategoryIds,
                  onCategoryChanged: _toggleCategory,
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.md,
              AppSpacing.lg,
              AppSpacing.lg,
            ),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => setState(_draftCategoryIds.clear),
                    child: const Text('Reset'),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: FilledButton(
                    onPressed: () =>
                        Navigator.of(context)
                            .pop(Set.unmodifiable(_draftCategoryIds)),
                    child: const Text('Terapkan'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _toggleCategory(String id, bool selected) {
    setState(() {
      if (selected) {
        _draftCategoryIds.add(id);
      } else {
        _draftCategoryIds.remove(id);
      }
    });
  }
}

class _CategoryFilterGroup extends StatelessWidget {
  const _CategoryFilterGroup({
    required this.title,
    required this.categories,
    required this.selectedCategoryIds,
    required this.onCategoryChanged,
  });

  final String title;
  final List<Category> categories;
  final Set<String> selectedCategoryIds;
  final void Function(String id, bool selected) onCategoryChanged;

  @override
  Widget build(BuildContext context) {
    if (categories.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
          child: Text(title, style: Theme.of(context).textTheme.titleMedium),
        ),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            for (final category in categories)
              AppFilterChip(
                label: category.name,
                selected: selectedCategoryIds.contains(category.id),
                onSelected: (selected) =>
                    onCategoryChanged(category.id, selected),
              ),
          ],
        ),
      ],
    );
  }
}
