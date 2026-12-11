import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_segmented_toggle.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/dialog_actions.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/error_state.dart';
import '../../../core/widgets/loading_indicator.dart';
import '../data/category_model.dart';
import '../data/category_utils.dart';
import 'category_provider.dart';

class CategoryMasterScreen extends StatefulWidget {
  const CategoryMasterScreen({super.key});

  @override
  State<CategoryMasterScreen> createState() => _CategoryMasterScreenState();
}

class _CategoryMasterScreenState extends State<CategoryMasterScreen> {
  String _selectedType = expenseCategoryType;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CategoryProvider>();
    final Widget content;

    if (provider.isLoading && provider.categories.isEmpty) {
      content = const LoadingIndicator();
    } else if (provider.errorMessage case final error?
        when provider.categories.isEmpty) {
      content = ErrorState(message: error, onRetry: provider.loadCategories);
    } else {
      final categories = provider.categoriesForType(_selectedType);
      content = categories.isEmpty
          ? const EmptyState(message: 'Belum ada kategori untuk tipe ini.')
          : ListView.builder(
              padding: const EdgeInsets.only(
                bottom: AppSpacing.floatingActionListPadding,
              ),
              itemCount: categories.length,
              itemBuilder: (context, index) => _CategoryTile(
                category: categories[index],
                onDelete: categories[index].isDefault
                    ? null
                    : () =>
                          _deleteCategory(context, provider, categories[index]),
              ),
            );
    }

    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: provider.isLoading
            ? null
            : () => _showAddCategoryDialog(context, provider),
        tooltip: 'Tambah kategori',
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Theme.of(context).colorScheme.onPrimary,
        shape: const CircleBorder(),
        child: const Icon(Icons.add_rounded),
      ),
      appBar: AppBar(title: const Text('Master Kategori')),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: AppSegmentedToggle<String>(
                options: const [
                  AppSegmentedOption(
                    value: expenseCategoryType,
                    label: 'Pengeluaran',
                  ),
                  AppSegmentedOption(
                    value: incomeCategoryType,
                    label: 'Pemasukan',
                  ),
                ],
                selected: _selectedType,
                onSelectionChanged: (type) =>
                    setState(() => _selectedType = type),
              ),
            ),
            if (provider.errorMessage case final error?
                when provider.categories.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                child: Text(
                  error,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            Expanded(child: content),
          ],
        ),
      ),
    );
  }

  Future<void> _showAddCategoryDialog(
    BuildContext context,
    CategoryProvider provider,
  ) async {
    await showDialog<void>(
      context: context,
      builder: (_) =>
          _AddCategoryDialog(provider: provider, initialType: _selectedType),
    );
  }

  Future<void> _deleteCategory(
    BuildContext context,
    CategoryProvider provider,
    Category category,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => ConfirmDialog(
        title: 'Hapus kategori?',
        message:
            'Kategori "${category.name}" akan dihapus. Transaksi lama tetap menyimpan nama kategorinya.',
        confirmLabel: 'Hapus',
      ),
    );
    if (!context.mounted || confirmed != true) return;
    await provider.deleteCategory(category.id);
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({required this.category, this.onDelete});

  final Category category;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final isDefault = category.isDefault;
    final theme = Theme.of(context);
    final titleStyle = theme.textTheme.titleMedium;
    return ListTile(
      leading: SvgPicture.asset(
        category.isDefault
            ? 'assets/icons/category/${category.id}.svg'
            : 'assets/icons/category/custom_category.svg',
        width: 40,
        height: 40,
        semanticsLabel: category.name,
      ),
      title: Row(
        children: [
          Flexible(
            child: Text(
              category.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: titleStyle,
            ),
          ),
          if (isDefault) ...[
            const SizedBox(width: AppSpacing.xs),
            Icon(
              Icons.lock_outline_rounded,
              size: titleStyle?.fontSize,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ],
        ],
      ),
      subtitle: Text.rich(
        TextSpan(
          text: category.id,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            fontFamily: 'monospace',
          ),
        ),
      ),
      trailing: isDefault
          ? null
          : IconButton(
              tooltip: 'Hapus kategori ${category.name}',
              onPressed: onDelete,
              icon: const Icon(Icons.delete_outline),
            ),
    );
  }
}

class _AddCategoryDialog extends StatefulWidget {
  const _AddCategoryDialog({required this.provider, required this.initialType});

  final CategoryProvider provider;
  final String initialType;

  @override
  State<_AddCategoryDialog> createState() => _AddCategoryDialogState();
}

class _AddCategoryDialogState extends State<_AddCategoryDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  late String _selectedType = widget.initialType;
  bool _isSubmitting = false;
  String? _errorMessage;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Tambah Kategori'),
      actionsPadding: const EdgeInsets.fromLTRB(
        AppSpacing.xl,
        0,
        AppSpacing.xl,
        AppSpacing.lg,
      ),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: double.infinity,
              child: TextFormField(
                controller: _nameController,
                enabled: !_isSubmitting,
                autofocus: true,
                maxLength: 30,
                decoration: const InputDecoration(
                  labelText: 'Nama kategori',
                  constraints: BoxConstraints(
                    minHeight: AppSpacing.inputHeight,
                  ),
                ),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Nama kategori tidak boleh kosong.'
                    : null,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            SizedBox(
              width: double.infinity,
              child: AppSegmentedToggle<String>(
                options: const [
                  AppSegmentedOption(
                    value: expenseCategoryType,
                    label: 'Pengeluaran',
                  ),
                  AppSegmentedOption(
                    value: incomeCategoryType,
                    label: 'Pemasukan',
                  ),
                ],
                selected: _selectedType,
                enabled: !_isSubmitting,
                minimumHeight: AppSpacing.inputHeight,
                onSelectionChanged: (type) {
                  setState(() {
                    _selectedType = type;
                    _errorMessage = null;
                  });
                },
              ),
            ),
            if (_errorMessage case final error?) ...[
              const SizedBox(height: AppSpacing.md),
              Text(
                error,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
          ],
        ),
      ),
      actions: [
        DialogActions(
          confirmLabel: 'Simpan',
          onCancel: _isSubmitting ? null : () => Navigator.of(context).pop(),
          onConfirm: _addCategory,
          isConfirmLoading: _isSubmitting,
          confirmLabelBold: true,
        ),
      ],
    );
  }

  Future<void> _addCategory() async {
    final form = _formKey.currentState;
    if (_isSubmitting || form == null || !form.validate()) return;

    setState(() => _isSubmitting = true);
    final added = await widget.provider.addCategory(
      name: _nameController.text,
      type: _selectedType,
    );
    if (!mounted) return;

    if (added) {
      Navigator.of(context).pop();
      return;
    }
    setState(() {
      _isSubmitting = false;
      _errorMessage = widget.provider.errorMessage;
    });
  }
}
