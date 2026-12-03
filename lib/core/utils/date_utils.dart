DateTime normalizeDate(DateTime date) {
  final localDate = date.toLocal();
  return DateTime(localDate.year, localDate.month, localDate.day);
}

DateTime startOfMonth(DateTime date) {
  final localDate = date.toLocal();
  return DateTime(localDate.year, localDate.month);
}

DateTime endOfMonth(DateTime date) {
  final localDate = date.toLocal();
  return DateTime(localDate.year, localDate.month + 1, 0);
}

DateTime startOfNextMonth(DateTime date) {
  final localDate = date.toLocal();
  return DateTime(localDate.year, localDate.month + 1);
}
