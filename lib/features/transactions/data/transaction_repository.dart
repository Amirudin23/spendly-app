import 'package:cloud_firestore/cloud_firestore.dart' as firestore;
import 'package:firebase_auth/firebase_auth.dart';

import '../../../core/constants/firestore_paths.dart';
import '../../../core/utils/date_utils.dart';
import 'transaction_model.dart';

class TransactionImportException implements Exception {
  const TransactionImportException(this.importedCount);

  final int importedCount;
}

class TransactionRepository {
  TransactionRepository({
    FirebaseAuth? firebaseAuth,
    firestore.FirebaseFirestore? firestoreInstance,
  }) : _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance,
       _firestore = firestoreInstance ?? firestore.FirebaseFirestore.instance;

  final FirebaseAuth _firebaseAuth;
  final firestore.FirebaseFirestore _firestore;

  Stream<List<Transaction>> watchTransactionsForMonth(DateTime month) {
    return watchTransactionsForRange(
      start: startOfMonth(month),
      endExclusive: startOfNextMonth(month),
    );
  }

  Stream<List<Transaction>> watchTransactionsForRange({
    required DateTime start,
    required DateTime endExclusive,
  }) {
    return _transactionsCollection()
        .where(
          FirestoreFields.date,
          isGreaterThanOrEqualTo: firestore.Timestamp.fromDate(start),
        )
        .where(
          FirestoreFields.date,
          isLessThan: firestore.Timestamp.fromDate(endExclusive),
        )
        .orderBy(FirestoreFields.date, descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(Transaction.fromFirestore)
              .toList(growable: false),
        );
  }

  Future<String> add(Transaction transaction) async {
    final data = transaction.toFirestore()
      ..[FirestoreFields.createdAt] = firestore.FieldValue.serverTimestamp()
      ..[FirestoreFields.updatedAt] = firestore.FieldValue.serverTimestamp();

    final document = await _transactionsCollection().add(data);
    return document.id;
  }

  Future<int> importTransactions(List<Transaction> transactions) async {
    if (transactions.isEmpty) return 0;

    final collection = _transactionsCollection();
    var importedCount = 0;
    for (var offset = 0; offset < transactions.length; offset += 450) {
      final batch = _firestore.batch();
      final chunk = transactions.skip(offset).take(450);
      for (final transaction in chunk) {
        final data = transaction.toFirestore()
          ..putIfAbsent(
            FirestoreFields.createdAt,
            firestore.FieldValue.serverTimestamp,
          )
          ..putIfAbsent(
            FirestoreFields.updatedAt,
            firestore.FieldValue.serverTimestamp,
          );
        batch.set(collection.doc(), data);
      }
      try {
        await batch.commit();
      } catch (_) {
        throw TransactionImportException(importedCount);
      }
      importedCount += chunk.length;
    }
    return importedCount;
  }

  Future<void> update(Transaction transaction) async {
    final id = transaction.id;
    if (id == null || id.isEmpty) {
      throw ArgumentError('ID transaksi diperlukan untuk mengubah data.');
    }

    final data = transaction.toFirestore()
      ..remove(FirestoreFields.createdAt)
      ..[FirestoreFields.updatedAt] = firestore.FieldValue.serverTimestamp();

    await _transactionsCollection().doc(id).update(data);
  }

  Future<void> delete(String id) async {
    if (id.isEmpty) throw ArgumentError.value(id, 'id', 'Tidak boleh kosong.');
    await _transactionsCollection().doc(id).delete();
  }

  firestore.CollectionReference<Map<String, dynamic>>
  _transactionsCollection() {
    final uid = _firebaseAuth.currentUser?.uid;
    if (uid == null) {
      throw StateError('Pengguna harus login untuk mengakses transaksi.');
    }

    return _firestore.collection(
      FirestorePaths.transactionsCollectionPath(uid),
    );
  }
}
