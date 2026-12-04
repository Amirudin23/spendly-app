import 'package:flutter/foundation.dart' show ChangeNotifier;

import '../../transactions/presentation/transaction_provider.dart';
import '../data/dashboard_aggregation.dart';
import '../data/dashboard_summary.dart';

class DashboardProvider extends ChangeNotifier {
  DashboardProvider(this._transactionProvider) {
    _summary = aggregateTransactions(_transactionProvider.transactions);
    _transactionProvider.addListener(_handleTransactionsChanged);
  }

  final TransactionProvider _transactionProvider;
  late DashboardSummary _summary;
  bool _isDisposed = false;

  DashboardSummary get summary => _summary;
  DateTime get selectedMonth => _transactionProvider.selectedMonth;
  bool get isLoading => _transactionProvider.isLoading;
  String? get errorMessage => _transactionProvider.errorMessage;

  void changeMonth(DateTime month) =>
      _transactionProvider.changeMonth(month);

  void reload() => _transactionProvider.reload();

  void _handleTransactionsChanged() {
    if (_isDisposed) return;
    _summary = aggregateTransactions(_transactionProvider.transactions);
    notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    _transactionProvider.removeListener(_handleTransactionsChanged);
    super.dispose();
  }
}
