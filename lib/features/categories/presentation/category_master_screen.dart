import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/confirm_dialog.dart';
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
      appBar: AppBar(
        title: const Text('Master Kategori'),
        actions: [
          IconButton(
            tooltip: 'Tambah kategori',
            onPressed: provider.isLoading
                ? null
                : () => _showAddCategoryDialog(context, provider),
            icon: const Icon(Icons.add),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: SegmentedButton<String>(
                segments: const [
                  ButtonSegment<String>(
                    value: expenseCategoryType,
                    label: Text('Pengeluaran'),
                    icon: Icon(Icons.arrow_upward),
                  ),
                  ButtonSegment<String>(
                    value: incomeCategoryType,
                    label: Text('Pemasukan'),
                    icon: Icon(Icons.arrow_downward),
                  ),
                ],
                selected: {_selectedType},
                onSelectionChanged: (selection) {
                  if (selection.isNotEmpty) {
                    setState(() => _selectedType = selection.first);
                  }
                },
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
    return ListTile(
      leading: Icon(isDefault ? Icons.lock_outline : Icons.label_outline),
      title: Text(category.name),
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
          ? const Chip(label: Text('Bawaan'))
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
      title: const Text('Tambah kategori'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _nameController,
              enabled: !_isSubmitting,
              autofocus: true,
              maxLength: 30,
              decoration: const InputDecoration(labelText: 'Nama kategori'),
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Nama kategori tidak boleh kosong.'
                  : null,
            ),
            const SizedBox(height: AppSpacing.sm),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment<String>(
                  value: expenseCategoryType,
                  label: Text('Pengeluaran'),
                ),
                ButtonSegment<String>(
                  value: incomeCategoryType,
                  label: Text('Pemasukan'),
                ),
              ],
              selected: {_selectedType},
              onSelectionChanged: _isSubmitting
                  ? null
                  : (selection) {
                      if (selection.isNotEmpty) {
                        setState(() {
                          _selectedType = selection.first;
                          _errorMessage = null;
                        });
                      }
                    },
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
        TextButton(
          onPressed: _isSubmitting ? null : () => Navigator.of(context).pop(),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: _isSubmitting ? null : _addCategory,
          child: _isSubmitting
              ? const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Simpan'),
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
