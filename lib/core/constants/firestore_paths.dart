abstract final class FirestorePaths {
  static const usersCollection = 'users';
  static const transactionsCollection = 'transactions';

  static String userDocument(String uid) => '$usersCollection/$uid';

  static String transactionsCollectionPath(String uid) =>
      '${userDocument(uid)}/$transactionsCollection';
}

abstract final class FirestoreFields {
  static const displayName = 'displayName';
  static const email = 'email';
  static const photoUrl = 'photoUrl';
  static const photoBase64 = 'photoBase64';
  static const date = 'date';
  static const description = 'description';
  static const type = 'type';
  static const amount = 'amount';
  static const categoryId = 'categoryId';
  static const categoryName = 'categoryName';
  static const createdAt = 'createdAt';
  static const updatedAt = 'updatedAt';
}
