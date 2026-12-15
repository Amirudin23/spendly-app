class TransactionFilter {
  const TransactionFilter({this.categoryIds = const {}, this.keyword = ''});

  static const none = TransactionFilter();

  final Set<String> categoryIds;
  final String keyword;

  bool get hasCategoryFilter => categoryIds.isNotEmpty;
  bool get hasKeyword => keyword.trim().isNotEmpty;
  bool get isActive => hasCategoryFilter || hasKeyword;

  TransactionFilter copyWith({Set<String>? categoryIds, String? keyword}) =>
      TransactionFilter(
        categoryIds: categoryIds ?? this.categoryIds,
        keyword: keyword ?? this.keyword,
      );
}
