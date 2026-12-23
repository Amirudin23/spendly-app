import 'dart:async';

import 'package:flutter/foundation.dart' show ChangeNotifier;
import 'package:material_ui/material_ui.dart' show DateTimeRange;

import '../../../core/utils/date_range_utils.dart';
import '../../../core/utils/date_utils.dart';
import '../data/daily_transaction_group.dart';
import '../data/transaction_model.dart';
import '../data/transaction_grouping.dart';
import '../data/transaction_filter.dart';
import '../data/transaction_filter_summary.dart';
import '../data/transaction_filter_utils.dart';
import '../data/transaction_repository.dart';

class TransactionProvider extends ChangeNotifier {
  TransactionProvider({required this.uid, TransactionRepository? repository})
    : _repository = repository ?? TransactionRepository() {
    unawaited(_listenToMonth());
  }

  final String uid;
  final TransactionRepository _repository;
  StreamSubscription<List<Transaction>>? _subscription;
  List<Transaction> _transactions = const [];
  List<DailyTransactionGroup> _dailyGroups = const [];
  DateTime _selectedMonth = startOfMonth(DateTime.now());
  bool _isLoading = false;
  bool _isMutating = false;
  bool _isDisposed = false;
  int _subscriptionVersion = 0;
  int _partialImportCount = 0;
  String? _errorMessage;
  TransactionFilter _filter = TransactionFilter.none;

  DateTimeRange? _dateRange;
  StreamSubscription<List<Transaction>>? _rangeSubscription;
  int _rangeVersion = 0;
  List<Transaction> _rangeTransactions = const [];
  bool _isRangeLoading = false;
  String? _rangeErrorMessage;

  DateTimeRange? get dateRange => _dateRange;
  List<Transaction> get rangeTransactions => _rangeTransactions;
  bool get isRangeLoading => _isRangeLoading;
  String? get rangeErrorMessage => _rangeErrorMessage;

  bool applyDateRange(DateTimeRange range) {
    if (_isDisposed || validateRange(range).status != RangeStatus.valid) {
      return false;
    }
    final normalized = normalizeRange(range);
    if (_dateRange == normalized) return true;
    unawaited(_listenToRange(normalized));
    return true;
  }

  void clearDateRange() {
    if (_dateRange == null) return;
    unawaited(_listenToRange(null));
  }

  List<Transaction> get transactions => _transactions;
  List<Transaction> get activeTransactions =>
      _dateRange == null ? transactions : rangeTransactions;
  bool get isActiveLoading => _dateRange == null ? isLoading : isRangeLoading;
  String? get activeErrorMessage =>
      _dateRange == null ? errorMessage : rangeErrorMessage;
  List<Transaction> get filteredTransactions =>
      filterTransactions(activeTransactions, _filter);
  List<DailyTransactionGroup> get filteredDailyGroups =>
      groupTransactionsByDay(filteredTransactions);
  TransactionFilterSummary get filteredSummary =>
      summarizeFilteredTransactions(filteredTransactions);
  List<DailyTransactionGroup> get dailyGroups =>
      List.unmodifiable(_dailyGroups);
  TransactionFilter get filter => _filter;
  DateTime get selectedMonth => _selectedMonth;
  bool get isLoading => _isLoading;
  bool get isMutating => _isMutating;
  int get partialImportCount => _partialImportCount;
  String? get errorMessage => _errorMessage;

  void applyCategories(Set<String> categoryIds) {
    _filter = _filter.copyWith(categoryIds: Set.unmodifiable(categoryIds));
    _notifyListeners();
  }

  void setKeyword(String keyword) {
    _filter = _filter.copyWith(keyword: keyword);
    _notifyListeners();
  }

  void clearAll() {
    if (!_filter.isActive) return;
    _filter = TransactionFilter.none;
    _notifyListeners();
  }

  void changeMonth(DateTime month) {
    final normalizedMonth = startOfMonth(month);
    if (normalizedMonth.year == _selectedMonth.year &&
        normalizedMonth.month == _selectedMonth.month) {
      return;
    }

    _selectedMonth = normalizedMonth;
    _transactions = const [];
    _dailyGroups = const [];
    unawaited(_listenToMonth());
  }

  void reload() {
    _transactions = const [];
    _dailyGroups = const [];
    unawaited(_listenToMonth());
  }

  void reloadActive() {
    if (_dateRange == null) {
      reload();
    } else {
      unawaited(_listenToRange(_dateRange));
    }
  }

  Future<String?> addTransaction(Transaction transaction) async {
    if (_isMutating) return null;

    _isMutating = true;
    _errorMessage = null;
    _notifyListeners();

    try {
      return await _repository.add(transaction);
    } catch (_) {
      _errorMessage = 'Transaksi tidak dapat disimpan. Silakan coba lagi.';
      return null;
    } finally {
      _isMutating = false;
      _notifyListeners();
    }
  }

  Future<bool> updateTransaction(Transaction transaction) async {
    if (_isMutating) return false;

    _isMutating = true;
    _errorMessage = null;
    _notifyListeners();

    try {
      await _repository.update(transaction);
      return true;
    } catch (_) {
      _errorMessage = 'Transaksi tidak dapat diperbarui. Silakan coba lagi.';
      return false;
    } finally {
      _isMutating = false;
      _notifyListeners();
    }
  }

  Future<int?> importTransactions(List<Transaction> transactions) async {
    if (_isMutating || transactions.isEmpty) return null;

    _isMutating = true;
    _errorMessage = null;
    _partialImportCount = 0;
    _notifyListeners();

    try {
      return await _repository.importTransactions(transactions);
    } on TransactionImportException catch (error) {
      _partialImportCount = error.importedCount;
      _errorMessage = error.importedCount == 0
          ? 'Transaksi tidak dapat diimpor. Periksa file dan koneksi lalu coba lagi.'
          : '${error.importedCount} transaksi sudah diimpor. Impor sisanya kembali.';
      return null;
    } catch (_) {
      _errorMessage = 'Transaksi tidak dapat diimpor. Periksa file dan koneksi lalu coba lagi.';
      return null;
    } finally {
      _isMutating = false;
      _notifyListeners();
    }
  }

  Future<bool> deleteTransaction(String id) async {
    if (_isMutating) return false;

    _isMutating = true;
    _errorMessage = null;
    _notifyListeners();

    try {
      await _repository.delete(id);
      return true;
    } catch (_) {
      _errorMessage = 'Transaksi tidak dapat dihapus. Silakan coba lagi.';
      return false;
    } finally {
      _isMutating = false;
      _notifyListeners();
    }
  }

  Future<void> _listenToMonth() async {
    final version = ++_subscriptionVersion;
    _isLoading = true;
    _errorMessage = null;
    _notifyListeners();

    try {
      await _subscription?.cancel();
      if (_isDisposed || version != _subscriptionVersion) return;

      _subscription = _repository
          .watchTransactionsForMonth(_selectedMonth)
          .listen(
            (transactions) {
              if (_isDisposed || version != _subscriptionVersion) return;
              _transactions = List.unmodifiable(transactions);
              _dailyGroups = groupTransactionsByDay(transactions);
              _isLoading = false;
              _errorMessage = null;
              _notifyListeners();
            },
            onError: (Object error) {
              if (_isDisposed || version != _subscriptionVersion) return;
              _isLoading = false;
              _errorMessage =
                  'Transaksi tidak dapat dimuat. Silakan coba lagi.';
              _notifyListeners();
            },
          );
    } catch (_) {
      if (_isDisposed || version != _subscriptionVersion) return;
      _isLoading = false;
      _errorMessage = 'Transaksi tidak dapat dimuat. Silakan coba lagi.';
      _notifyListeners();
    }
  }

  Future<void> _listenToRange(DateTimeRange? range) async {
    final version = ++_rangeVersion;
    final previous = _rangeSubscription;
    _rangeSubscription = null;
    _dateRange = range;
    _rangeTransactions = const [];
    _isRangeLoading = range != null;
    _rangeErrorMessage = null;
    _notifyListeners();

    bool isCurrent() => !_isDisposed && version == _rangeVersion;

    void onError(Object error) {
      if (!isCurrent() || range == null) return;
      _isRangeLoading = false;
      _rangeErrorMessage = 'Transaksi tidak dapat dimuat. Silakan coba lagi.';
      _notifyListeners();
    }

    try {
      await previous?.cancel();
      if (!isCurrent() || range == null) return;
      final bounds = rangeQueryBounds(range);
      _rangeSubscription = _repository
          .watchTransactionsForRange(
            start: bounds.start,
            endExclusive: bounds.endExclusive,
          )
          .listen((transactions) {
            if (!isCurrent()) return;
            _rangeTransactions = List.unmodifiable(transactions);
            _isRangeLoading = false;
            _rangeErrorMessage = null;
            _notifyListeners();
          }, onError: onError);
    } catch (error) {
      onError(error);
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    clearDateRange();
    final subscription = _subscription;
    if (subscription != null) unawaited(subscription.cancel());
    super.dispose();
  }

  void _notifyListeners() {
    if (!_isDisposed) notifyListeners();
  }
}
