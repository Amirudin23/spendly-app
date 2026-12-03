import 'package:cloud_firestore/cloud_firestore.dart' as firestore;
import 'package:firebase_auth/firebase_auth.dart';

import '../../../core/constants/firestore_paths.dart';
import '../../../core/utils/date_utils.dart';
import 'transaction_model.dart';

class TransactionRepository {
  TransactionRepository({
    FirebaseAuth? firebaseAuth,
    firestore.FirebaseFirestore? firestoreInstance,
  }) : _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance,
       _firestore = firestoreInstance ?? firestore.FirebaseFirestore.instance;

  final FirebaseAuth _firebaseAuth;
  final firestore.FirebaseFirestore _firestore;

  Stream<List<Transaction>> watchTransactionsForMonth(DateTime month) {
    final start = firestore.Timestamp.fromDate(startOfMonth(month));
    final nextMonth = firestore.Timestamp.fromDate(startOfNextMonth(month));

    return _transactionsCollection()
        .where(FirestoreFields.date, isGreaterThanOrEqualTo: start)
        .where(FirestoreFields.date, isLessThan: nextMonth)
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
