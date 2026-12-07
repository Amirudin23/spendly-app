import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:flutter/services.dart' show rootBundle;

import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../data/transaction_csv_parser.dart';
import '../data/transaction_model.dart';
import 'transaction_provider.dart';

class ImportTransactionsScreen extends StatefulWidget {
  const ImportTransactionsScreen({super.key});

  @override
  State<ImportTransactionsScreen> createState() =>
      _ImportTransactionsScreenState();
}

class _ImportTransactionsScreenState extends State<ImportTransactionsScreen> {
  List<Transaction>? _transactions;
  String? _fileName;
  String? _errorMessage;
  bool _isPicking = false;
  bool _isImporting = false;
  bool _isSavingTemplate = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Impor transaksi')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.file_upload_outlined,
                    size: 32,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text('Impor dari CSV', style: theme.textTheme.titleMedium),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'Pilih CSV dengan kolom date, description, type, amount, '
                    'categoryId, dan categoryName. Kolom createdAt dan '
                    'updatedAt boleh dikosongkan. Impor menambahkan data, '
                    'jadi jangan impor ulang file yang sama.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    'Tipe harus income atau expense. Nominal berupa angka '
                    'positif tanpa pemisah. Tanggal memakai ISO 8601.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          OutlinedButton.icon(
            onPressed: _isPicking || _isImporting || _isSavingTemplate
                ? null
                : _downloadTemplate,
            icon: _isSavingTemplate
                ? const SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.download_outlined),
            label: Text(
              _isSavingTemplate
                  ? 'Menyiapkan template...'
                  : 'Unduh template CSV',
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          OutlinedButton.icon(
            onPressed: _isPicking || _isImporting || _isSavingTemplate
                ? null
                : _pickCsv,
            icon: _isPicking
                ? const SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.folder_open_outlined),
            label: Text(_isPicking ? 'Membaca file...' : 'Pilih file CSV'),
          ),
          if (_fileName case final fileName?) ...[
            const SizedBox(height: AppSpacing.md),
            Card(
              child: ListTile(
                leading: const Icon(Icons.description_outlined),
                title: Text(
                  fileName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Text(
                  '${_transactions?.length ?? 0} transaksi siap diimpor',
                ),
              ),
            ),
          ],
          if (_errorMessage case final error?) ...[
            const SizedBox(height: AppSpacing.md),
            Text(error, style: TextStyle(color: theme.colorScheme.error)),
          ],
          if (_transactions case final transactions?
              when transactions.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.lg),
            FilledButton.icon(
              onPressed: _isImporting || _isPicking ? null : _confirmImport,
              icon: _isImporting
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.file_download_done_outlined),
              label: Text(
                _isImporting
                    ? 'Mengimpor...'
                    : 'Impor ${transactions.length} transaksi',
              ),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _downloadTemplate() async {
    setState(() {
      _isSavingTemplate = true;
      _errorMessage = null;
    });

    try {
      final data = await rootBundle.load('assets/docs/template_transaksi.csv');
      final bytes = data.buffer.asUint8List(
        data.offsetInBytes,
        data.lengthInBytes,
      );
      final savedFile = await FilePicker.saveFile(
        fileName: 'template_transaksi.csv',
        bytes: bytes,
      );
      if (!mounted || savedFile == null) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Template CSV berhasil disimpan.')),
      );
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Template tidak dapat disimpan. Silakan coba lagi.';
      });
    } finally {
      if (mounted) setState(() => _isSavingTemplate = false);
    }
  }

  Future<void> _pickCsv() async {
    setState(() {
      _isPicking = true;
      _errorMessage = null;
    });

    try {
      final file = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: const ['csv'],
      );
      if (!mounted || file == null) return;

      final bytes = await file.readAsBytes();
      final parsedTransactions = TransactionCsvParser.parseBytes(bytes);
      setState(() {
        _transactions = parsedTransactions;
        _fileName = file.name;
      });
    } on FormatException catch (error) {
      if (!mounted) return;
      setState(() {
        _transactions = null;
        _fileName = null;
        _errorMessage = error.message.toString();
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _transactions = null;
        _fileName = null;
        _errorMessage = 'File tidak dapat dibuka. Pilih file CSV yang valid.';
      });
    } finally {
      if (mounted) setState(() => _isPicking = false);
    }
  }

  Future<void> _confirmImport() async {
    final transactions = _transactions;
    if (transactions == null || transactions.isEmpty) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => ConfirmDialog(
        title: 'Impor transaksi?',
        message:
            '${transactions.length} transaksi akan ditambahkan ke akun ini. '
            'Data yang sudah ada tidak diubah.',
        confirmLabel: 'Impor',
      ),
    );
    if (!mounted || confirmed != true) return;

    setState(() {
      _isImporting = true;
      _errorMessage = null;
    });
    final transactionProvider = context.read<TransactionProvider>();
    final importedCount = await transactionProvider.importTransactions(
      transactions,
    );
    if (!mounted) return;

    if (importedCount == null) {
      setState(() {
        _isImporting = false;
        final partialCount = transactionProvider.partialImportCount;
        if (partialCount > 0) {
          _transactions = transactions.skip(partialCount).toList();
        }
        _errorMessage = transactionProvider.errorMessage;
      });
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$importedCount transaksi berhasil diimpor.')),
    );
    Navigator.of(context).pop();
  }
}
