abstract final class FirestorePaths {
  static const usersCollection = 'users';
  static const transactionsCollection = 'transactions';
  static const categoriesCollection = 'categories';

  static String userDocument(String uid) => '$usersCollection/$uid';

  static String transactionsCollectionPath(String uid) =>
      '${userDocument(uid)}/$transactionsCollection';

  static String categoriesCollectionPath(String uid) =>
      '${userDocument(uid)}/$categoriesCollection';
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
  static const categoryDocumentId = 'id';
  static const categoryName = 'categoryName';
  static const name = 'name';
  static const isDefault = 'isDefault';
  static const createdAt = 'createdAt';
  static const updatedAt = 'updatedAt';
}
