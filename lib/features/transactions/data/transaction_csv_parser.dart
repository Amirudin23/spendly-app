import 'dart:convert';

import '../../../core/utils/date_utils.dart';
import 'transaction_model.dart';

class TransactionCsvParser {
  TransactionCsvParser._();

  static const _requiredHeaders = {
    'date',
    'description',
    'type',
    'amount',
    'categoryId',
    'categoryName',
  };

  static List<Transaction> parseBytes(List<int> bytes) {
    final contents = utf8.decode(bytes, allowMalformed: false);
    return parse(contents);
  }

  static List<Transaction> parse(String contents) {
    final rows = _parseRows(contents.replaceFirst('\uFEFF', ''));
    if (rows.isEmpty) throw const FormatException('File CSV masih kosong.');

    final headers = rows.first.map((header) => header.trim()).toList();
    final headerIndexes = <String, int>{};
    for (var index = 0; index < headers.length; index++) {
      final header = headers[index];
      if (header.isEmpty) continue;
      if (headerIndexes.containsKey(header)) {
        throw FormatException('Kolom "$header" tercantum lebih dari sekali.');
      }
      headerIndexes[header] = index;
    }

    final missingHeaders = _requiredHeaders.difference(
      headerIndexes.keys.toSet(),
    );
    if (missingHeaders.isNotEmpty) {
      throw FormatException(
        'Kolom wajib tidak ditemukan: ${missingHeaders.join(', ')}.',
      );
    }

    final transactions = <Transaction>[];
    for (var rowIndex = 1; rowIndex < rows.length; rowIndex++) {
      final row = rows[rowIndex];
      if (row.every((cell) => cell.trim().isEmpty)) continue;
      final rowNumber = rowIndex + 1;
      if (row.length != headers.length) {
        throw FormatException(
          'Jumlah kolom pada baris $rowNumber tidak sesuai dengan header.',
        );
      }

      String field(String name) {
        final index = headerIndexes[name];
        return index == null ? '' : row[index].trim();
      }

      final type = field('type');
      if (type != 'income' && type != 'expense') {
        throw FormatException(
          'Tipe pada baris $rowNumber harus "income" atau "expense".',
        );
      }

      final amountText = field('amount');
      final amount = int.tryParse(amountText);
      if (amount == null ||
          amount <= 0 ||
          !RegExp(r'^\d+$').hasMatch(amountText)) {
        throw FormatException(
          'Nominal pada baris $rowNumber harus bilangan bulat positif tanpa pemisah.',
        );
      }

      final description = field('description');
      if (description.length > 100) {
        throw FormatException(
          'Deskripsi pada baris $rowNumber melebihi 100 karakter.',
        );
      }

      final categoryId = field('categoryId');
      final categoryName = field('categoryName');
      if (categoryId.isEmpty || categoryName.isEmpty) {
        throw FormatException(
          'Kategori pada baris $rowNumber harus memiliki ID dan nama.',
        );
      }

      final date = _parseDate(field('date'), 'date', rowNumber);
      final createdAt = _optionalDate('createdAt', field, rowNumber);
      final updatedAt = _optionalDate('updatedAt', field, rowNumber);
      transactions.add(
        Transaction(
          date: normalizeDate(date.toLocal()),
          description: description,
          type: type,
          amount: amount,
          categoryId: categoryId,
          categoryName: categoryName,
          createdAt: createdAt,
          updatedAt: updatedAt,
        ),
      );
    }

    if (transactions.isEmpty) {
      throw const FormatException('Tidak ada baris transaksi untuk diimpor.');
    }
    return List.unmodifiable(transactions);
  }

  static DateTime? _optionalDate(
    String header,
    String Function(String) field,
    int rowNumber,
  ) {
    final value = field(header);
    return value.isEmpty
        ? null
        : _parseDate(value, header, rowNumber).toLocal();
  }

  static DateTime _parseDate(String value, String field, int rowNumber) {
    final parsed = DateTime.tryParse(value);
    if (parsed == null) {
      throw FormatException(
        'Format $field pada baris $rowNumber tidak valid. Gunakan ISO 8601.',
      );
    }
    return parsed;
  }

  static List<List<String>> _parseRows(String input) {
    final rows = <List<String>>[];
    var row = <String>[];
    final field = StringBuffer();
    var inQuotes = false;

    void finishField() {
      row.add(field.toString());
      field.clear();
    }

    void finishRow() {
      finishField();
      rows.add(row);
      row = <String>[];
    }

    for (var index = 0; index < input.length; index++) {
      final character = input[index];
      if (inQuotes) {
        if (character == '"') {
          if (index + 1 < input.length && input[index + 1] == '"') {
            field.write('"');
            index++;
          } else {
            inQuotes = false;
          }
        } else {
          field.write(character);
        }
        continue;
      }

      if (character == '"' && field.length == 0) {
        inQuotes = true;
      } else if (character == ',') {
        finishField();
      } else if (character == '\n' || character == '\r') {
        finishRow();
        if (character == '\r' &&
            index + 1 < input.length &&
            input[index + 1] == '\n') {
          index++;
        }
      } else {
        field.write(character);
      }
    }

    if (inQuotes) {
      throw const FormatException('Tanda kutip CSV tidak berpasangan.');
    }
    if (field.length > 0 || row.isNotEmpty) finishRow();
    return rows;
  }
}
