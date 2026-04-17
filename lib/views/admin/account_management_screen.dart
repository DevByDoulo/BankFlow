import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../core/constants.dart';
import '../../core/session_manager.dart';
import '../../models/account_model.dart';
import '../../viewmodels/account_viewmodel.dart';
import '../../services/security_audit_service.dart';

class AccountManagementScreen extends StatefulWidget {
  const AccountManagementScreen({super.key});

  @override
  State<AccountManagementScreen> createState() =>
      _AccountManagementScreenState();
}

class _AccountManagementScreenState extends State<AccountManagementScreen> {
  final NumberFormat _currencyFormat =
      NumberFormat.currency(symbol: '', decimalDigits: 0);
  final DateFormat _dateFormat = DateFormat('dd MMM yyyy');

  String? _accountId;
  AccountModel? _account;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadAccount();
    });
  }

  void _loadAccount() {
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args != null && args is String) {
      _accountId = args;
      _fetchAccount();
    } else {
      setState(() {
        _isLoading = false;
        _errorMessage = 'ID de compte non fourni';
      });
    }
  }

  Future<void> _fetchAccount() async {
    final accountVM = context.read<AccountViewModel>();
    final account = accountVM.allAccounts.firstWhere(
      (acc) => acc.id == _accountId,
      orElse: () => throw Exception('Compte non trouvé'),
    );

    setState(() {
      _account = account;
      _isLoading = false;
    });
  }

  Future<void> _updateAccountStatus(String newStatus) async {
    if (_accountId == null) return;

    final confirmed = await _showConfirmDialog(
      title: newStatus == 'suspendu'
          ? 'Suspendre le compte'
          : 'Réactiver le compte',
      message: newStatus == 'suspendu'
          ? 'Êtes-vous sûr de vouloir suspendre ce compte? Le client ne pourra plus effectuer d\'opérations.'
          : 'Êtes-vous sûr de vouloir réactiver ce compte? Le client pourra à nouveau effectuer des opérations.',
      confirmText: newStatus == 'suspendu' ? 'Suspendre' : 'Réactiver',
      confirmColor: newStatus == 'suspendu'
          ? AppConstants.warningColor
          : AppConstants.successColor,
    );

    if (!confirmed) return;

    setState(() {
      _isLoading = true;
    });

    final accountVM = context.read<AccountViewModel>();
    final success = await accountVM.updateAccountStatus(_accountId!, newStatus);

    setState(() {
      _isLoading = false;
    });

    if (success && mounted) {
      final admin = UserSession();
      await SecurityAuditService().logAccountStatusChanged(
        admin.userId,
        admin.userName,
        _account!.nom,
        newStatus,
      );
      await _fetchAccount();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(newStatus == 'suspendu'
              ? 'Compte suspendu avec succès'
              : 'Compte réactivé avec succès'),
          backgroundColor: AppConstants.successColor,
        ),
      );
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content:
              Text(accountVM.errorMessage ?? 'Erreur lors de la mise à jour'),
          backgroundColor: AppConstants.errorColor,
        ),
      );
    }
  }

  Future<void> _deleteAccount() async {
    final confirmed = await _showConfirmDialog(
      title: 'Supprimer le compte',
      message:
          'Êtes-vous sûr de vouloir supprimer définitivement ce compte? Cette action est irréversible.',
      confirmText: 'Supprimer',
      confirmColor: AppConstants.errorColor,
    );

    if (!confirmed) return;

    setState(() {
      _isLoading = true;
    });

    final accountVM = context.read<AccountViewModel>();
    final success = await accountVM.deleteAccount(_accountId!);

    setState(() {
      _isLoading = false;
    });

    if (success && mounted) {
      final admin = UserSession();
      await SecurityAuditService().logAccountDeleted(
        admin.userId,
        admin.userName,
        _account!.nom,
      );
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Compte supprimé avec succès'),
          backgroundColor: AppConstants.successColor,
        ),
      );
      Navigator.pop(context);
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content:
              Text(accountVM.errorMessage ?? 'Erreur lors de la suppression'),
          backgroundColor: AppConstants.errorColor,
        ),
      );
    }
  }

  Future<bool> _showConfirmDialog({
    required String title,
    required String message,
    required String confirmText,
    required Color confirmColor,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: confirmColor,
              foregroundColor: Colors.white,
            ),
            child: Text(confirmText),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F9FC),
      appBar: AppBar(
        backgroundColor: const Color(0xFF00327D),
        foregroundColor: Colors.white,
        title: const Text(
          'Gestion du compte',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        elevation: 0,
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFF00327D)),
      );
    }

    if (_errorMessage != null || _account == null) {
      return _buildErrorState();
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildAccountHeader(),
          const SizedBox(height: 20),
          _buildAccountDetails(),
          const SizedBox(height: 20),
          _buildStatusSection(),
          const SizedBox(height: 20),
          _buildActionsSection(),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline,
            size: 64,
            color: Colors.grey.shade300,
          ),
          const SizedBox(height: 16),
          Text(
            _errorMessage ?? 'Compte non trouvé',
            style: const TextStyle(
              fontSize: 16,
              color: Color(0xFF737784),
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF00327D),
              foregroundColor: Colors.white,
            ),
            child: const Text('Retour'),
          ),
        ],
      ),
    );
  }

  Widget _buildAccountHeader() {
    final statusColor = _getStatusColor(_account!.statut);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: const Color(0xFF00327D).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(
                  Icons.account_balance_wallet_outlined,
                  color: Color(0xFF00327D),
                  size: 30,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _account!.nom,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1A1A1A),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _account!.email,
                      style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFF737784),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: statusColor,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  _getStatusLabel(_account!.statut),
                  style: TextStyle(
                    color: statusColor,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAccountDetails() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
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
            'Détails du compte',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Color(0xFF1A1A1A),
            ),
          ),
          const SizedBox(height: 16),
          _buildDetailRow('Numéro de compte', _account!.numeroCompte),
          _buildDetailRow('Type de compte', _account!.typeCompte),
          _buildDetailRow('Solde',
              '${_currencyFormat.format(_account!.solde)} ${_account!.devise}'),
          _buildDetailRow('Agence', _account!.agence),
          _buildDetailRow('Créé le', _dateFormat.format(_account!.createdAt)),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              color: Color(0xFF737784),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: Color(0xFF1A1A1A),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusSection() {
    final statusColor = _getStatusColor(_account!.statut);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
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
            'Statut actuel',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Color(0xFF1A1A1A),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: statusColor,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                _getStatusLabel(_account!.statut),
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: statusColor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionsSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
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
            'Actions',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Color(0xFF1A1A1A),
            ),
          ),
          const SizedBox(height: 16),
          if (_account!.statut == AppConstants.statusActif) ...[
            _buildActionButton(
              icon: Icons.pause_circle_outline,
              label: 'Suspendre le compte',
              color: AppConstants.warningColor,
              onTap: () => _updateAccountStatus('suspendu'),
            ),
            const SizedBox(height: 12),
            _buildActionButton(
              icon: Icons.delete_outline,
              label: 'Supprimer le compte',
              color: AppConstants.errorColor,
              onTap: _deleteAccount,
            ),
          ] else if (_account!.statut == 'suspendu') ...[
            _buildActionButton(
              icon: Icons.play_circle_outline,
              label: 'Réactiver le compte',
              color: AppConstants.successColor,
              onTap: () => _updateAccountStatus(AppConstants.statusActif),
            ),
            const SizedBox(height: 12),
            _buildActionButton(
              icon: Icons.delete_outline,
              label: 'Supprimer le compte',
              color: AppConstants.errorColor,
              onTap: _deleteAccount,
            ),
          ] else ...[
            _buildActionButton(
              icon: Icons.play_circle_outline,
              label: 'Réactiver le compte',
              color: AppConstants.successColor,
              onTap: () => _updateAccountStatus(AppConstants.statusActif),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(width: 12),
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
            const Spacer(),
            Icon(Icons.chevron_right, color: color, size: 24),
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'actif':
        return AppConstants.successColor;
      case 'suspendu':
        return AppConstants.warningColor;
      case 'supprime':
        return AppConstants.errorColor;
      default:
        return const Color(0xFF737784);
    }
  }

  String _getStatusLabel(String status) {
    switch (status) {
      case 'actif':
        return 'Actif';
      case 'suspendu':
        return 'Suspendu';
      case 'supprime':
        return 'Supprimé';
      default:
        return status;
    }
  }
}
