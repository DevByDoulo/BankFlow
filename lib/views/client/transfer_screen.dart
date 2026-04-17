import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../core/session_manager.dart';
import '../../core/constants.dart';
import '../../models/account_model.dart';
import '../../viewmodels/account_viewmodel.dart';
import '../../viewmodels/transaction_viewmodel.dart';
import '../../services/transfer_service.dart';

class TransferScreen extends StatefulWidget {
  const TransferScreen({super.key});

  @override
  State<TransferScreen> createState() => _TransferScreenState();
}

class _TransferScreenState extends State<TransferScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _recipientController = TextEditingController();

  final TransferService _transferService = TransferService();
  final NumberFormat _currencyFormat =
      NumberFormat.currency(symbol: '', decimalDigits: 0);

  AccountModel? _selectedAccount;
  AccountModel? _selectedRecipient;
  List<AccountModel> _userAccounts = [];
  List<AccountModel> _recipientSuggestions = [];
  bool _isLoading = false;
  String? _errorMessage;
  double _estimatedFee = 0;
  double _totalAmount = 0;

  @override
  void initState() {
    super.initState();
    _loadUserAccounts();
  }

  void _loadUserAccounts() async {
    final accountVM = context.read<AccountViewModel>();
    final currentUserId = UserSession().userId;

    // Load all accounts if not loaded
    if (accountVM.allAccounts.isEmpty) {
      await accountVM.loadAllAccounts();
    }

    setState(() {
      _userAccounts = accountVM.accounts;
      if (_userAccounts.isNotEmpty) {
        _selectedAccount = _userAccounts.first;
        _updateFee();
      }

      // Show available recipients
      _recipientSuggestions = accountVM.allAccounts
          .where((acc) => acc.userId != currentUserId)
          .toList();
    });
  }

  void _updateFee() {
    if (_selectedAccount == null || _amountController.text.isEmpty) {
      setState(() {
        _estimatedFee = 0;
        _totalAmount = 0;
      });
      return;
    }

    final amount = double.tryParse(_amountController.text) ?? 0;

    _estimatedFee =
        _transferService.calculateFee(amount, _selectedAccount!.typeCompte);
    _totalAmount = amount + _estimatedFee;
    _errorMessage = null;
  }

  void _searchRecipients(String query) {
    final accountVM = context.read<AccountViewModel>();
    final currentUserId = UserSession().userId;

    if (query.isEmpty) {
      final suggestions = accountVM.allAccounts
          .where((acc) => acc.userId != currentUserId)
          .toList();
      setState(() {
        _recipientSuggestions = suggestions;
        _selectedRecipient = null;
      });
      return;
    }

    final suggestions = accountVM.allAccounts.where((acc) {
      final matchesQuery =
          acc.nom.toLowerCase().contains(query.toLowerCase()) ||
              acc.numeroCompte.toLowerCase().contains(query.toLowerCase()) ||
              acc.email.toLowerCase().contains(query.toLowerCase());
      final notCurrentUser = acc.userId != currentUserId;
      return matchesQuery && notCurrentUser;
    }).toList();

    setState(() {
      _recipientSuggestions = suggestions;
    });
  }

  void _selectRecipient(AccountModel account) {
    setState(() {
      _selectedRecipient = account;
      _recipientController.text = account.nom;
      _recipientSuggestions = [];
    });
  }

  String _maskAccountNumber(String numero) {
    if (numero.length < 4) return numero;
    final last4 = numero.substring(numero.length - 4);
    return '**** **** **** $last4';
  }

  Future<void> _executeTransfer() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedAccount == null || _selectedRecipient == null) {
      setState(() {
        _errorMessage =
            'Veuillez sélectionner un compte émetteur et un destinataire';
      });
      return;
    }

    final amount = double.parse(_amountController.text);
    if (amount <= 0) {
      setState(() {
        _errorMessage = 'Le montant doit être supérieur à 0';
      });
      return;
    }

    if (_selectedAccount!.id == _selectedRecipient!.id) {
      setState(() {
        _errorMessage = 'Vous ne pouvez pas transférér vers le même compte';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final result = await _transferService.transferMoney(
      fromAccountId: _selectedAccount!.id,
      toAccountId: _selectedRecipient!.id,
      amount: amount,
      fromAccountType: _selectedAccount!.typeCompte,
      userId: UserSession().userId,
      userName: UserSession().userName,
    );

    setState(() {
      _isLoading = false;
    });

    if (result['success'] == true) {
      if (mounted) {
        context.read<AccountViewModel>().loadAccounts(UserSession().userId);
        context
            .read<TransactionViewModel>()
            .loadUserTransactions(UserSession().userId);

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                'Transfert de ${_currencyFormat.format(amount)} F effectué avec succès'),
            backgroundColor: AppConstants.successColor,
          ),
        );

        Navigator.pop(context);
      }
    } else {
      setState(() {
        _errorMessage = result['error'] ?? 'Erreur lors du transfert';
      });
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _recipientController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F9FC),
      appBar: AppBar(
        backgroundColor: const Color(0xFF00327D),
        foregroundColor: Colors.white,
        title: const Text(
          'Transfert d\'argent',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildAccountSelector(),
              const SizedBox(height: 20),
              _buildRecipientField(),
              const SizedBox(height: 20),
              _buildAmountField(),
              const SizedBox(height: 16),
              _buildFeeInfo(),
              if (_errorMessage != null) ...[
                const SizedBox(height: 16),
                _buildErrorMessage(),
              ],
              const SizedBox(height: 24),
              _buildTransferButton(),
              const SizedBox(height: 16),
              _buildSecurityInfo(),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAccountSelector() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Compte émetteur',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 14,
              color: Color(0xFF1A1A1A),
            ),
          ),
          const SizedBox(height: 12),
          if (_userAccounts.isEmpty)
            const Text('Aucun compte disponible')
          else
            ..._userAccounts.map((account) => _buildAccountOption(account)),
        ],
      ),
    );
  }

  Widget _buildAccountOption(AccountModel account) {
    final isSelected = _selectedAccount?.id == account.id;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedAccount = account;
          _updateFee();
        });
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xFF00327D).withValues(alpha: 0.1)
              : const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? const Color(0xFF00327D) : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: isSelected
                    ? const Color(0xFF00327D)
                    : const Color(0xFF737784),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                account.typeCompte.toLowerCase() == 'epargne'
                    ? Icons.savings_outlined
                    : account.typeCompte.toLowerCase() == 'vip'
                        ? Icons.star_outlined
                        : Icons.account_balance_wallet_outlined,
                color: Colors.white,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    account.nom,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                      color: isSelected
                          ? const Color(0xFF00327D)
                          : const Color(0xFF1A1A1A),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Compte ${account.typeCompte}',
                    style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFF737784),
                    ),
                  ),
                ],
              ),
            ),
            Text(
              '${_currencyFormat.format(account.solde)}',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 14,
                color: isSelected
                    ? const Color(0xFF00327D)
                    : const Color(0xFF1A1A1A),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecipientField() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Destinataire',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 14,
              color: Color(0xFF1A1A1A),
            ),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _recipientController,
            decoration: InputDecoration(
              hintText: 'Rechercher par nom ou numéro...',
              hintStyle:
                  const TextStyle(fontSize: 13, color: Color(0xFF737784)),
              prefixIcon: const Icon(Icons.search, color: Color(0xFF00327D)),
              filled: true,
              fillColor: const Color(0xFFF8FAFC),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            ),
            onChanged: _searchRecipients,
          ),
          if (_recipientSuggestions.isNotEmpty) ...[
            const SizedBox(height: 8),
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 120),
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: _recipientSuggestions.length,
                itemBuilder: (context, index) {
                  final recipient = _recipientSuggestions[index];
                  return ListTile(
                    dense: true,
                    leading: CircleAvatar(
                      radius: 16,
                      backgroundColor: const Color(0xFF00327D),
                      child: Text(
                        recipient.nom.isNotEmpty
                            ? recipient.nom[0].toUpperCase()
                            : '?',
                        style:
                            const TextStyle(color: Colors.white, fontSize: 12),
                      ),
                    ),
                    title: Text(recipient.nom,
                        style: const TextStyle(fontSize: 13)),
                    subtitle: Text(_maskAccountNumber(recipient.numeroCompte),
                        style: const TextStyle(fontSize: 11)),
                    onTap: () => _selectRecipient(recipient),
                  );
                },
              ),
            ),
          ],
          if (_selectedRecipient != null) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppConstants.successColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.check_circle,
                      color: AppConstants.successColor, size: 18),
                  const SizedBox(width: 8),
                  Text(
                    _selectedRecipient!.nom,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildAmountField() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Montant',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 14,
              color: Color(0xFF1A1A1A),
            ),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _amountController,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              hintText: 'Entrez le montant',
              hintStyle: const TextStyle(
                fontSize: 13,
                color: Color(0xFF737784),
              ),
              prefixIcon:
                  const Icon(Icons.attach_money, color: Color(0xFF00327D)),
              suffixText: 'F',
              suffixStyle: const TextStyle(
                fontWeight: FontWeight.w600,
                color: Color(0xFF00327D),
              ),
              filled: true,
              fillColor: const Color(0xFFF8FAFC),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            ),
            onChanged: (_) => _updateFee(),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Veuillez entrer un montant';
              }
              final amount = double.tryParse(value);
              if (amount == null || amount <= 0) {
                return 'Montant invalide';
              }
              return null;
            },
          ),
        ],
      ),
    );
  }

  Widget _buildFeeInfo() {
    if (_amountController.text.isEmpty || _selectedAccount == null) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF0F4FF),
        borderRadius: BorderRadius.circular(12),
        border:
            Border.all(color: const Color(0xFF00327D).withValues(alpha: 0.2)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Frais de transfert',
                style: TextStyle(
                  fontSize: 13,
                  color: Color(0xFF737784),
                ),
              ),
              Text(
                '${_currencyFormat.format(_estimatedFee)} F',
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF00327D),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Divider(height: 1),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total à débiter',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                  color: Color(0xFF1A1A1A),
                ),
              ),
              Text(
                '${_currencyFormat.format(_totalAmount)} F',
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                  color: Color(0xFF00327D),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildErrorMessage() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppConstants.errorColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border:
            Border.all(color: AppConstants.errorColor.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline,
              color: AppConstants.errorColor, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              _errorMessage!,
              style: const TextStyle(
                color: AppConstants.errorColor,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTransferButton() {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: ElevatedButton(
        onPressed: _isLoading ? null : _executeTransfer,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF00327D),
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          elevation: 0,
        ),
        child: _isLoading
            ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              )
            : const Text(
                'Effectuer le transfert',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
      ),
    );
  }

  Widget _buildSecurityInfo() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Row(
        children: [
          Icon(Icons.lock_outline, color: Color(0xFF737784), size: 18),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              'Vos transactions sont sécurisées et chiffrées',
              style: TextStyle(
                fontSize: 12,
                color: Color(0xFF737784),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
