import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../core/session_manager.dart';
import '../../models/transaction_model.dart';
import '../../viewmodels/transaction_viewmodel.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final NumberFormat _currencyFormat =
      NumberFormat.currency(symbol: '', decimalDigits: 0);
  final DateFormat _dateFormat = DateFormat('dd MMM yyyy');
  final DateFormat _timeFormat = DateFormat('HH:mm');

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadTransactions();
  }

  void _loadTransactions() {
    final userId = UserSession().userId;
    context.read<TransactionViewModel>().loadUserTransactions(userId);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F9FC),
      body: Column(
        children: [
          _buildHeader(),
          _buildTabBar(),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildTransactionList('all'),
                _buildTransactionList('sent'),
                _buildTransactionList('received'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF00327D), Color(0xFF0047AB)],
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Text(
                    'Historique',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.refresh, color: Colors.white),
                    onPressed: _loadTransactions,
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Consumer<TransactionViewModel>(
                builder: (context, transactionVM, _) {
                  final count = transactionVM.transactions.length;
                  return Text(
                    '$count transactions',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xCCFFFFFF),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      color: const Color(0xFF00327D),
      child: TabBar(
        controller: _tabController,
        indicatorColor: Colors.white,
        indicatorWeight: 3,
        labelColor: Colors.white,
        unselectedLabelColor: Color(0xCCFFFFFF),
        labelStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
        tabs: const [
          Tab(text: 'Tout'),
          Tab(text: 'Envoyés'),
          Tab(text: 'Reçus'),
        ],
      ),
    );
  }

  Widget _buildTransactionList(String filter) {
    return Consumer<TransactionViewModel>(
      builder: (context, transactionVM, _) {
        if (transactionVM.isLoading) {
          return const Center(
            child: CircularProgressIndicator(color: Color(0xFF00327D)),
          );
        }

        List<TransactionModel> transactions = transactionVM.transactions;

        if (filter == 'sent') {
          transactions =
              transactions.where((t) => t.type == 'transfert').toList();
        } else if (filter == 'received') {
          transactions = transactions
              .where((t) => t.type == 'depot' || t.type == 'versement')
              .toList();
        }

        if (transactions.isEmpty) {
          return _buildEmptyState();
        }

        return RefreshIndicator(
          onRefresh: () async => _loadTransactions(),
          color: const Color(0xFF00327D),
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: transactions.length,
            itemBuilder: (context, index) {
              final transaction = transactions[index];
              return _buildTransactionItem(transaction);
            },
          ),
        );
      },
    );
  }

  Widget _buildTransactionItem(TransactionModel transaction) {
    final isCredit = transaction.type == 'depot' ||
        transaction.type == 'versement' ||
        transaction.type == 'credit';
    final IconData icon;
    final Color iconColor;
    final String description;

    switch (transaction.type) {
      case 'transfert':
        icon = Icons.send_outlined;
        iconColor = const Color(0xFF00327D);
        description = 'Transfert';
        break;
      case 'depot':
      case 'versement':
        icon = Icons.add_circle_outline;
        iconColor = const Color(0xFF22C55E);
        description = 'Dépôt';
        break;
      case 'retrait':
        icon = Icons.remove_circle_outline;
        iconColor = const Color(0xFFEF4444);
        description = 'Retrait';
        break;
      case 'paiement':
        icon = Icons.payment_outlined;
        iconColor = const Color(0xFFF59E0B);
        description = 'Paiement';
        break;
      default:
        icon = Icons.swap_horiz;
        iconColor = const Color(0xFF737784);
        description = transaction.type;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: iconColor, size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  description,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    color: Color(0xFF1A1A1A),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${_dateFormat.format(transaction.date)} à ${_timeFormat.format(transaction.date)}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF737784),
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${isCredit ? '+' : '-'}${_currencyFormat.format(transaction.montant)}',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                  color: isCredit
                      ? const Color(0xFF22C55E)
                      : const Color(0xFF1A1A1A),
                ),
              ),
              if (transaction.frais > 0) ...[
                const SizedBox(height: 4),
                Text(
                  'Frais: ${_currencyFormat.format(transaction.frais)}',
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF737784),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.receipt_long_outlined,
            size: 80,
            color: Colors.grey.shade300,
          ),
          const SizedBox(height: 16),
          const Text(
            'Aucune transaction',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Color(0xFF737784),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Vos transactions apparaîtront ici',
            style: TextStyle(
              fontSize: 14,
              color: Color(0xFF737784),
            ),
          ),
        ],
      ),
    );
  }
}
