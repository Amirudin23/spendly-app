import '../../../core/constants/firestore_paths.dart';

class Category {
  const Category({
    required this.id,
    required this.name,
    required this.type,
    required this.isDefault,
  });

  final String id;
  final String name;
  final String type;
  final bool isDefault;

  factory Category.fromMap(Map<dynamic, dynamic> map) {
    return Category(
      id: map[FirestoreFields.categoryDocumentId] as String,
      name: map[FirestoreFields.name] as String,
      type: map[FirestoreFields.type] as String,
      isDefault: map[FirestoreFields.isDefault] as bool,
    );
  }

  Map<String, dynamic> toMap() => {
    FirestoreFields.categoryDocumentId: id,
    FirestoreFields.name: name,
    FirestoreFields.type: type,
    FirestoreFields.isDefault: isDefault,
  };
}
