import 'package:flutter/foundation.dart';
import '../models/transaction_model.dart';
import '../services/transfer_service.dart';
import '../core/transfer_fee_strategy.dart';
import '../core/notification_observer.dart';

class TransactionViewModel extends ChangeNotifier
    implements NotificationObserver {
  final TransferService _transferService = TransferService();

  List<TransactionModel> _transactions = [];
  List<TransactionModel> _incomingTransactions = [];
  bool _isLoading = false;
  String? _errorMessage;
  String? _selectedAccountId;
  String? _selectedAccountType;

  List<TransactionModel> get transactions => _transactions;
  List<TransactionModel> get incomingTransactions => _incomingTransactions;
  List<TransactionModel> get allTransactions => _allTransactions;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  int get totalTransactionsCount => _allTransactions.length;

  double get totalTransactionsAmount =>
      _allTransactions.fold(0, (total, t) => total + t.montant);

  double get totalDebit =>
      _transactions.fold(0, (total, t) => total + t.montant);
  double get totalCredit =>
      _incomingTransactions.fold(0, (total, t) => total + t.montant);

  TransactionViewModel();

  List<TransactionModel> _allTransactions = [];

  Future<void> loadAllTransactions() async {
    _isLoading = true;
    notifyListeners();

    try {
      _allTransactions = await _transferService.getAllTransactions();
    } catch (e) {
      _errorMessage = e.toString();
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadUserTransactions(String userId) async {
    _isLoading = true;
    notifyListeners();

    try {
      _transactions = await _transferService.getUserTransactions(userId);
    } catch (e) {
      _errorMessage = e.toString();
    }

    _isLoading = false;
    notifyListeners();
  }

  void setAccount(String accountId, String accountType) {
    _selectedAccountId = accountId;
    _selectedAccountType = accountType;
    _loadRecentTransactions();
    _watchTransactions(accountId);
  }

  Future<void> _loadRecentTransactions() async {
    if (_selectedAccountId == null) return;
    _isLoading = true;
    notifyListeners();

    try {
      _transactions =
          await _transferService.getTransactionHistory(_selectedAccountId!);
      _isLoading = false;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
    }
    notifyListeners();
  }

  void _watchTransactions(String accountId) {
    _transferService.watchTransactions(accountId).listen((list) {
      _transactions = list;
      notifyListeners();
    });

    _transferService.watchIncomingTransactions(accountId).listen((list) {
      _incomingTransactions = list;
      notifyListeners();
    });
  }

  double calculateFee(double amount) {
    if (_selectedAccountType == null) return 0;
    return _transferService.calculateFee(amount, _selectedAccountType!);
  }

  String getFeeType(String accountType) {
    final context = TransferFeeContext();
    switch (accountType.toLowerCase()) {
      case 'courant':
        context.setStrategy(CourantTransferFee());
        break;
      case 'epargne':
        context.setStrategy(EpargneTransferFee());
        break;
      case 'vip':
        context.setStrategy(VipTransferFee());
        break;
      default:
        context.setStrategy(CourantTransferFee());
    }
    return context.feeType;
  }

  Future<Map<String, dynamic>> transferMoney({
    required String fromAccountId,
    required String toAccountId,
    required double amount,
    String? description,
  }) async {
    if (_selectedAccountType == null) {
      return {'success': false, 'error': 'Type de compte non défini'};
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _transferService.transferMoney(
        fromAccountId: fromAccountId,
        toAccountId: toAccountId,
        amount: amount,
        fromAccountType: _selectedAccountType!,
        description: description,
      );

      _isLoading = false;
      notifyListeners();

      if (result['success'] == true) {
        await _loadRecentTransactions();
      }

      return result;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
      return {'success': false, 'error': e.toString()};
    }
  }

  @override
  void onNotificationReceived(NotificationData data) {
    if (data.transactionId != null) {
      _loadRecentTransactions();
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
