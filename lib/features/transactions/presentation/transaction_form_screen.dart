import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_icons.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_segmented_toggle.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/utils/date_utils.dart';
import '../../../core/utils/rupiah_input_formatter.dart';
import '../../../core/widgets/app_svg_icon.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../categories/data/category_model.dart';
import '../../categories/data/category_utils.dart';
import '../../categories/presentation/category_provider.dart';
import '../data/transaction_model.dart';
import 'transaction_provider.dart';

class TransactionFormScreen extends StatefulWidget {
  const TransactionFormScreen({this.transaction, super.key});

  final Transaction? transaction;

  @override
  State<TransactionFormScreen> createState() => _TransactionFormScreenState();
}

class _TransactionFormScreenState extends State<TransactionFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _descriptionController;
  late final TextEditingController _amountController;
  late DateTime _selectedDate;
  late String _selectedType;
  String? _selectedCategoryId;
  bool _isSubmitting = false;

  bool get _isEditing => widget.transaction != null;

  @override
  void initState() {
    super.initState();
    final transaction = widget.transaction;
    _selectedDate = transaction?.date ?? DateTime.now();
    _selectedType = transaction?.type ?? expenseCategoryType;
    _selectedCategoryId = transaction?.categoryId;
    _descriptionController = TextEditingController(
      text: transaction?.description ?? '',
    );
    _amountController = TextEditingController(
      text: transaction == null
          ? ''
          : RupiahInputFormatter.formatAmount(transaction.amount),
    );
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final categoryProvider = context.watch<CategoryProvider>();
    final transactionProvider = context.watch<TransactionProvider>();
    final categories = categoryProvider.categoriesForType(_selectedType);
    final originalTransaction = widget.transaction;
    final needsSnapshotOption =
        originalTransaction != null &&
        originalTransaction.categoryId == _selectedCategoryId &&
        originalTransaction.type == _selectedType &&
        !categories.any(
          (category) => category.id == originalTransaction.categoryId,
        );
    final categoryItems = categories
        .map(
          (category) => DropdownMenuItem<String>(
            value: category.id,
            child: Text(category.name, overflow: TextOverflow.ellipsis),
          ),
        )
        .toList();
    if (needsSnapshotOption) {
      categoryItems.add(
        DropdownMenuItem<String>(
          value: originalTransaction.categoryId,
          child: Text(
            '${originalTransaction.categoryName} (kategori lama)',
            overflow: TextOverflow.ellipsis,
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Ubah transaksi' : 'Tambah transaksi'),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: [
              OutlinedButton.icon(
                onPressed: _isSubmitting ? null : _selectDate,
                icon: const Icon(Icons.calendar_month_outlined),
                label: Text(formatDateWithWeekdayIndonesian(_selectedDate)),
              ),
              const SizedBox(height: AppSpacing.lg),
              AppSegmentedToggle<String>(
                options: const [
                  AppSegmentedOption(
                    value: expenseCategoryType,
                    label: 'Pengeluaran',
                    icon: AppSvgIcon(asset: AppIcons.expense, size: 20),
                  ),
                  AppSegmentedOption(
                    value: incomeCategoryType,
                    label: 'Pemasukan',
                    icon: AppSvgIcon(asset: AppIcons.income, size: 20),
                  ),
                ],
                selected: _selectedType,
                enabled: !_isSubmitting,
                onSelectionChanged: (type) => _changeType({type}),
              ),
              const SizedBox(height: AppSpacing.lg),
              DropdownButtonFormField<String>(
                key: ValueKey(
                  '$_selectedType-${categories.length}-$_selectedCategoryId',
                ),
                initialValue: _selectedCategoryId,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Kategori'),
                items: categoryItems,
                onChanged: _isSubmitting || categoryItems.isEmpty
                    ? null
                    : _selectCategory,
                validator: (value) =>
                    value == null || value.isEmpty ? 'Pilih kategori.' : null,
              ),
              if (categoryProvider.isLoading) ...[
                const SizedBox(height: AppSpacing.sm),
                const LinearProgressIndicator(),
              ],
              if (categoryProvider.errorMessage case final error?) ...[
                const SizedBox(height: AppSpacing.sm),
                _FormErrorMessage(message: error),
              ],
              const SizedBox(height: AppSpacing.lg),
              TextFormField(
                controller: _descriptionController,
                enabled: !_isSubmitting,
                decoration: const InputDecoration(
                  labelText: 'Deskripsi (opsional)',
                  border: OutlineInputBorder(),
                ),
                maxLength: 100,
                maxLines: 2,
              ),
              const SizedBox(height: AppSpacing.sm),
              TextFormField(
                controller: _amountController,
                enabled: !_isSubmitting,
                decoration: const InputDecoration(
                  labelText: 'Nominal',
                  prefixText: 'Rp ',
                  border: OutlineInputBorder(),
                ),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: false,
                ),
                inputFormatters: [RupiahInputFormatter()],
                validator: (value) {
                  final amount = _parseAmount(value ?? '');
                  if (amount == null || amount <= 0) {
                    return 'Masukkan nominal lebih dari 0.';
                  }
                  return null;
                },
              ),
              if (transactionProvider.errorMessage case final error?) ...[
                const SizedBox(height: AppSpacing.lg),
                _FormErrorMessage(message: error),
              ],
              const SizedBox(height: AppSpacing.xl),
              Row(
                children: [
                  if (_isEditing) ...[
                    Expanded(
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Theme.of(context).colorScheme.error,
                          side: BorderSide(
                            color: Theme.of(context).colorScheme.error,
                          ),
                        ),
                        onPressed: _isSubmitting ? null : _deleteTransaction,
                        child: const Text('Hapus'),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                  ],
                  Expanded(
                    child: FilledButton(
                      onPressed: _isSubmitting ? null : _saveTransaction,
                      child: _isSubmitting
                          ? Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                SizedBox.square(
                                  dimension: 18,
                                  child: CircularProgressIndicator(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onPrimary,
                                    strokeWidth: 2,
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.sm),
                                Text(
                                  'Menyimpan...',
                                  style: Theme.of(context).textTheme.labelLarge
                                      ?.copyWith(
                                        color: Theme.of(context)
                                            .colorScheme
                                            .onPrimary,
                                        fontWeight: FontWeight.w700,
                                      ),
                                ),
                              ],
                            )
                          : Text(
                              'Simpan',
                              style: Theme.of(context).textTheme.labelLarge
                                  ?.copyWith(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onPrimary,
                                    fontWeight: FontWeight.w700,
                                  ),
                            ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _selectDate() async {
    final selectedDate = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(1900),
      lastDate: DateTime(2100),
    );
    if (selectedDate == null || !mounted) return;
    setState(() => _selectedDate = normalizeDate(selectedDate));
  }

  void _changeType(Set<String> selection) {
    if (selection.isEmpty) return;
    final newType = selection.first;
    final categoryExists = context
        .read<CategoryProvider>()
        .categoriesForType(newType)
        .any((category) => category.id == _selectedCategoryId);

    setState(() {
      _selectedType = newType;
      if (!categoryExists) _selectedCategoryId = null;
    });
  }

  void _selectCategory(String? id) {
    setState(() => _selectedCategoryId = id);
  }

  Future<void> _saveTransaction() async {
    final form = _formKey.currentState;
    if (_isSubmitting || form == null || !form.validate()) return;

    final amount = _parseAmount(_amountController.text);
    if (amount == null || amount <= 0) return;

    final category = _findSelectedCategory();
    final originalTransaction = widget.transaction;
    final categoryName =
        category?.name ??
        (originalTransaction != null &&
                originalTransaction.categoryId == _selectedCategoryId &&
                originalTransaction.type == _selectedType
            ? originalTransaction.categoryName
            : null);
    final categoryId = _selectedCategoryId;
    if (categoryName == null || categoryId == null) return;

    final transaction = Transaction(
      id: originalTransaction?.id,
      date: normalizeDate(_selectedDate),
      description: _descriptionController.text.trim(),
      type: _selectedType,
      amount: amount,
      categoryId: categoryId,
      categoryName: categoryName,
      createdAt: originalTransaction?.createdAt,
      updatedAt: originalTransaction?.updatedAt,
    );

    setState(() => _isSubmitting = true);
    final provider = context.read<TransactionProvider>();
    final saved = _isEditing
        ? await provider.updateTransaction(transaction)
        : await provider.addTransaction(transaction) != null;

    if (!mounted) return;
    setState(() => _isSubmitting = false);
    if (!saved) return;

    if (provider.dateRange == null) provider.changeMonth(transaction.date);
    Navigator.of(context).pop();
  }

  Future<void> _deleteTransaction() async {
    final transaction = widget.transaction;
    final id = transaction?.id;
    if (_isSubmitting || id == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => const ConfirmDialog(
        title: 'Hapus transaksi?',
        message:
            'Transaksi ini akan dihapus. Tindakan ini tidak dapat dibatalkan.',
        confirmLabel: 'Hapus',
      ),
    );
    if (!mounted || confirmed != true) return;

    setState(() => _isSubmitting = true);
    final deleted = await context.read<TransactionProvider>().deleteTransaction(
      id,
    );
    if (!mounted) return;
    setState(() => _isSubmitting = false);
    if (deleted) Navigator.of(context).pop();
  }

  Category? _findSelectedCategory() {
    for (final category in context.read<CategoryProvider>().categoriesForType(
      _selectedType,
    )) {
      if (category.id == _selectedCategoryId) return category;
    }
    return null;
  }

  int? _parseAmount(String value) {
    return int.tryParse(value.replaceAll('.', ''));
  }
}

class _FormErrorMessage extends StatelessWidget {
  const _FormErrorMessage({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Text(
      message,
      style: Theme.of(context).textTheme.bodySmall
          ?.copyWith(color: Theme.of(context).colorScheme.error),
    );
  }
}
