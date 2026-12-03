import 'package:cloud_firestore/cloud_firestore.dart' as firestore;

import '../../../core/constants/firestore_paths.dart';
import '../../../core/utils/date_utils.dart';

class Transaction {
  const Transaction({
    this.id,
    required this.date,
    required this.description,
    required this.type,
    required this.amount,
    required this.categoryId,
    required this.categoryName,
    this.createdAt,
    this.updatedAt,
  });

  final String? id;
  final DateTime date;
  final String description;
  final String type;
  final int amount;
  final String categoryId;
  final String categoryName;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  factory Transaction.fromFirestore(
    firestore.DocumentSnapshot<Map<String, dynamic>> snapshot,
  ) {
    final data = snapshot.data();
    if (data == null) {
      throw FormatException(
        'Dokumen transaksi ${snapshot.id} tidak memiliki data.',
      );
    }

    final rawDate = data[FirestoreFields.date];
    if (rawDate is! firestore.Timestamp) {
      throw const FormatException('Tanggal transaksi tidak valid.');
    }

    return Transaction(
      id: snapshot.id,
      date: normalizeDate(rawDate.toDate().toLocal()),
      description: data[FirestoreFields.description] as String,
      type: data[FirestoreFields.type] as String,
      amount: data[FirestoreFields.amount] as int,
      categoryId: data[FirestoreFields.categoryId] as String,
      categoryName: data[FirestoreFields.categoryName] as String,
      createdAt: _readTimestamp(data[FirestoreFields.createdAt]),
      updatedAt: _readTimestamp(data[FirestoreFields.updatedAt]),
    );
  }

  Map<String, dynamic> toFirestore() {
    final data = <String, dynamic>{
      FirestoreFields.date: firestore.Timestamp.fromDate(normalizeDate(date)),
      FirestoreFields.description: description,
      FirestoreFields.type: type,
      FirestoreFields.amount: amount,
      FirestoreFields.categoryId: categoryId,
      FirestoreFields.categoryName: categoryName,
    };

    final createdAtValue = createdAt;
    if (createdAtValue != null) {
      data[FirestoreFields.createdAt] = firestore.Timestamp.fromDate(
        createdAtValue,
      );
    }

    final updatedAtValue = updatedAt;
    if (updatedAtValue != null) {
      data[FirestoreFields.updatedAt] = firestore.Timestamp.fromDate(
        updatedAtValue,
      );
    }

    return data;
  }

  static DateTime? _readTimestamp(Object? value) {
    return value is firestore.Timestamp ? value.toDate().toLocal() : null;
  }
}
