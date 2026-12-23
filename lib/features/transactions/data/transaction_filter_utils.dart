import '../../categories/data/category_model.dart';
import 'transaction_filter.dart';
import 'transaction_model.dart';

bool matchesKeyword(Transaction transaction, String keyword) {
  final words = keyword.trim().toLowerCase().split(RegExp(r'\s+'));
  if (words.isEmpty || words.first.isEmpty) return true;

  final searchableText =
      '${transaction.description} ${transaction.categoryName}'.toLowerCase();
  final amount = transaction.amount.toString();
  return words.every((word) {
    if (searchableText.contains(word)) return true;
    return RegExp(r'^\d+$').hasMatch(word) && amount.contains(word);
  });
}

List<Transaction> filterTransactions(
  List<Transaction> transactions,
  TransactionFilter filter,
) {
  if (!filter.isActive) return List.unmodifiable(transactions);
  return List.unmodifiable(
    transactions.where((transaction) {
      final matchesCategory =
          !filter.hasCategoryFilter ||
          filter.categoryIds.contains(transaction.categoryId);
      return matchesCategory &&
          (!filter.hasKeyword || matchesKeyword(transaction, filter.keyword));
    }),
  );
}

List<Category> buildFilterOptions({
  required Iterable<Category> masterCategories,
  required Iterable<Transaction> sourceTransactions,
}) {
  final byId = <String, Category>{};
  final defaultOrder = <String, int>{};
  for (final category in masterCategories) {
    if (category.isDefault) defaultOrder[category.id] = defaultOrder.length;
    byId.putIfAbsent(category.id, () => category);
  }
  for (final transaction in sourceTransactions) {
    byId.putIfAbsent(
      transaction.categoryId,
      () => Category(
        id: transaction.categoryId,
        name: transaction.categoryName,
        type: transaction.type,
        isDefault: transaction.categoryId.startsWith('default_'),
      ),
    );
  }

  final options = byId.values.toList();
  options.sort((first, second) {
    final typeOrder = _typeOrder(first.type).compareTo(_typeOrder(second.type));
    if (typeOrder != 0) return typeOrder;
    if (first.isDefault != second.isDefault) return first.isDefault ? -1 : 1;
    if (first.isDefault) {
      return (defaultOrder[first.id] ?? 0).compareTo(
        defaultOrder[second.id] ?? 0,
      );
    }
    final nameOrder = first.name.toLowerCase().compareTo(
      second.name.toLowerCase(),
    );
    return nameOrder != 0 ? nameOrder : first.id.compareTo(second.id);
  });
  return List.unmodifiable(options);
}

int _typeOrder(String type) => switch (type) {
  'expense' => 0,
  'income' => 1,
  _ => 2,
};
