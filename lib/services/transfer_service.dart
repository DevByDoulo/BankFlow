import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';
import '../models/transaction_model.dart';
import '../core/transfer_fee_strategy.dart';
import 'security_audit_service.dart';
import 'notification_storage_service.dart';

class TransferService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final Uuid _uuid = const Uuid();
  final TransferFeeContext _feeContext = TransferFeeContext();

  Future<Map<String, dynamic>> transferMoney({
    required String fromAccountId,
    required String toAccountId,
    required double amount,
    required String fromAccountType,
    String? description,
    String? userId,
    String? userName,
  }) async {
    try {
      _setTransferStrategy(fromAccountType);

      final fee = _feeContext.calculateFee(amount);
      final totalAmount = amount + fee;

      final fromDoc =
          await _firestore.collection('accounts').doc(fromAccountId).get();
      final toDoc =
          await _firestore.collection('accounts').doc(toAccountId).get();

      if (!fromDoc.exists || !toDoc.exists) {
        return {'success': false, 'error': 'Compte non trouvé'};
      }

      final fromBalance = (fromDoc.data()!['solde'] as num).toDouble();
      final toName = toDoc.data()?['nom']?.toString() ?? 'Inconnu';

      if (fromBalance < totalAmount) {
        return {'success': false, 'error': 'Solde insuffisant'};
      }

      final batch = _firestore.batch();

      batch.update(
        _firestore.collection('accounts').doc(fromAccountId),
        {'solde': FieldValue.increment(-totalAmount)},
      );

      batch.update(
        _firestore.collection('accounts').doc(toAccountId),
        {'solde': FieldValue.increment(amount)},
      );

      final transactionId = _uuid.v4();
      final transaction = TransactionModel(
        id: transactionId,
        fromAccount: fromAccountId,
        toAccount: toAccountId,
        montant: amount,
        frais: fee,
        type: 'transfert',
        date: DateTime.now(),
        description: 'Transfert vers $toName',
      );

      batch.set(
        _firestore.collection('transactions').doc(transactionId),
        transaction.toMap(),
      );

      await batch.commit();

      if (userId != null && userName != null) {
        SecurityAuditService().logTransfer(userId, userName, amount);

        final toDoc =
            await _firestore.collection('accounts').doc(toAccountId).get();
        if (toDoc.exists) {
          final toUserId = toDoc.data()?['userId'] as String?;
          if (toUserId != null) {
            await NotificationService().createNotification(
              userId: toUserId,
              title: 'Crédit reçu',
              body: 'Vous avez reçu $amount F sur votre compte',
              type: 'credit',
            );
          }
        }
      }

      return {
        'success': true,
        'transaction': transaction,
        'fee': fee,
        'totalAmount': totalAmount,
      };
    } catch (e) {
      return {'success': false, 'error': e.toString()};
    }
  }

  void _setTransferStrategy(String accountType) {
    switch (accountType.toLowerCase()) {
      case 'courant':
        _feeContext.setStrategy(CourantTransferFee());
        break;
      case 'epargne':
        _feeContext.setStrategy(EpargneTransferFee());
        break;
      case 'vip':
        _feeContext.setStrategy(VipTransferFee());
        break;
      default:
        _feeContext.setStrategy(CourantTransferFee());
    }
  }

  double calculateFee(double amount, String accountType) {
    _setTransferStrategy(accountType);
    return _feeContext.calculateFee(amount);
  }

  Future<double> _getDailyTransfers(String? userId, String accountId) async {
    if (userId == null) return 0;

    final snapshot = await _firestore
        .collection('transactions')
        .where('fromAccount', isEqualTo: accountId)
        .get();

    double total = 0;
    final today = DateTime.now();
    final startOfDay = DateTime(today.year, today.month, today.day);

    for (var doc in snapshot.docs) {
      final dateStr = doc.data()['date'] as String?;
      if (dateStr != null) {
        final date = DateTime.tryParse(dateStr);
        if (date != null && date.isAfter(startOfDay)) {
          final montant = (doc.data()['montant'] as num?)?.toDouble() ?? 0;
          total += montant;
        }
      }
    }
    return total;
  }

  Map<String, dynamic> validateTransfer(
      double amount, String accountType, double currentBalance) {
    final fee = calculateFee(amount, accountType);
    final totalAmount = amount + fee;

    final errors = <String>[];

    if (totalAmount > currentBalance) {
      errors.add('Solde insuffisant');
    }
    if (currentBalance <= 0) {
      errors.add('Compte vide');
    }

    if (errors.isEmpty) {
      return {'valid': true, 'fee': fee, 'total': totalAmount};
    }
    return {'valid': false, 'errors': errors};
  }

  Stream<List<TransactionModel>> watchTransactions(String accountId) {
    return _firestore
        .collection('transactions')
        .where('fromAccount', isEqualTo: accountId)
        .orderBy('date', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => TransactionModel.fromMap(doc.data(), doc.id))
            .toList());
  }

  Stream<List<TransactionModel>> watchIncomingTransactions(String accountId) {
    return _firestore
        .collection('transactions')
        .where('toAccount', isEqualTo: accountId)
        .orderBy('date', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => TransactionModel.fromMap(doc.data(), doc.id))
            .toList());
  }

  Future<List<TransactionModel>> getTransactionHistory(String accountId,
      {int limit = 50}) async {
    final snapshot = await _firestore
        .collection('transactions')
        .where('fromAccount', isEqualTo: accountId)
        .limit(limit * 2)
        .get();

    final transactions = snapshot.docs
        .map((doc) => TransactionModel.fromMap(doc.data(), doc.id))
        .toList();

    transactions.sort((a, b) => b.date.compareTo(a.date));
    return transactions.take(limit).toList();
  }

  Future<List<TransactionModel>> getUserTransactions(String userId,
      {int limit = 50}) async {
    final accountsSnapshot = await _firestore
        .collection('accounts')
        .where('userId', isEqualTo: userId)
        .get();

    if (accountsSnapshot.docs.isEmpty) {
      return [];
    }

    final accountIds = accountsSnapshot.docs.map((doc) => doc.id).toList();

    final transactions = <TransactionModel>[];

    for (final accountId in accountIds) {
      final sentSnapshot = await _firestore
          .collection('transactions')
          .where('fromAccount', isEqualTo: accountId)
          .limit(limit)
          .get();

      final receivedSnapshot = await _firestore
          .collection('transactions')
          .where('toAccount', isEqualTo: accountId)
          .limit(limit)
          .get();

      transactions.addAll(sentSnapshot.docs
          .map((doc) => TransactionModel.fromMap(doc.data(), doc.id)));
      transactions.addAll(receivedSnapshot.docs
          .map((doc) => TransactionModel.fromMap(doc.data(), doc.id)));
    }

    transactions.sort((a, b) => b.date.compareTo(a.date));
    return transactions.take(limit).toList();
  }

  Future<List<TransactionModel>> getAllTransactions({int limit = 1000}) async {
    final snapshot =
        await _firestore.collection('transactions').limit(limit * 2).get();

    final transactions = snapshot.docs
        .map((doc) => TransactionModel.fromMap(doc.data(), doc.id))
        .toList();

    transactions.sort((a, b) => b.date.compareTo(a.date));
    return transactions.take(limit).toList();
  }
}
