import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/routes.dart';
import '../../core/session_manager.dart';
import '../../models/user_model.dart';
import '../../viewmodels/account_viewmodel.dart';
import '../../viewmodels/transaction_viewmodel.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  UserModel? _user;

  @override
  void initState() {
    super.initState();
    _user = UserSession().getUser();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  void _loadData() {
    if (_user != null) {
      context.read<AccountViewModel>().loadAccounts(_user!.uid);
      context.read<TransactionViewModel>().loadUserTransactions(_user!.uid);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FB),
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(child: _buildHeader()),
            SliverToBoxAdapter(child: _buildWealthCard()),
            SliverToBoxAdapter(child: _buildQuickActions()),
            SliverToBoxAdapter(child: _buildRecentActivities()),
            SliverToBoxAdapter(child: _buildFeatureSpotlight()),
            const SliverToBoxAdapter(child: SizedBox(height: 100)),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNavBar(),
    );
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Bonjour';
    if (hour < 18) return 'Bon après-midi';
    return 'Bonsoir';
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: const Color(0xFF00327D),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Icon(
                  Icons.person,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _getGreeting(),
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 12,
                      color: const Color(0xFF434653).withValues(alpha: 0.8),
                    ),
                  ),
                  Text(
                    _user?.nom ?? 'Client',
                    style: const TextStyle(
                      fontFamily: 'Manrope',
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF00327D),
                    ),
                  ),
                ],
              ),
            ],
          ),
          Row(
            children: [
              Image.asset(
                'assets/images/logo.jpeg',
                width: 32,
                height: 32,
              ),
              const SizedBox(width: 8),
              IconButton(
                onPressed: () {
                  Navigator.pushNamed(context, AppRoutes.notifications);
                },
                icon: const Icon(
                  Icons.notifications_outlined,
                  color: Color(0xFF00327D),
                ),
              ),
              if (_user?.role == 'admin')
                IconButton(
                  onPressed: () {
                    Navigator.pushReplacementNamed(
                        context, AppRoutes.adminDashboard);
                  },
                  icon: const Icon(
                    Icons.admin_panel_settings,
                    color: Color(0xFF00327D),
                  ),
                ),
              IconButton(
                onPressed: () {
                  Navigator.pushNamed(context, AppRoutes.profile);
                },
                icon: const Icon(
                  Icons.person_outline,
                  color: Color(0xFF00327D),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildWealthCard() {
    return Consumer<AccountViewModel>(
      builder: (context, accountVM, _) {
        final accounts = accountVM.accounts;
        double totalSolde = 0;
        String? numeroCompte;

        if (accounts.isNotEmpty) {
          for (var account in accounts) {
            totalSolde += account.solde;
          }
          numeroCompte = accounts.first.numeroCompte;
        }

        return Container(
          margin: const EdgeInsets.fromLTRB(24, 8, 24, 16),
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF00327D), Color(0xFF0047AB)],
            ),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF00327D).withValues(alpha: 0.3),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Solde Total',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 12,
                          color: Colors.white.withValues(alpha: 0.7),
                          letterSpacing: 1,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${totalSolde.toStringAsFixed(0)} ',
                        style: const TextStyle(
                          fontFamily: 'Manrope',
                          fontSize: 32,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        'FCFA',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: Colors.white.withValues(alpha: 0.8),
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(
                      Icons.account_balance_wallet,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Numéro de compte',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 10,
                          color: Colors.white.withValues(alpha: 0.6),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        numeroCompte != null
                            ? '**** **** **** ${numeroCompte.substring(numeroCompte.length - 4)}'
                            : '---- ---- ---- ----',
                        style: const TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 14,
                          color: Colors.white,
                          letterSpacing: 2,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      _buildMiniAvatar(),
                      const SizedBox(width: 4),
                      _buildMiniAvatar(),
                    ],
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildMiniAvatar() {
    return Container(
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFF00327D), width: 2),
        color: Colors.white.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(14),
      ),
    );
  }

  Widget _buildQuickActions() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        children: [
          Expanded(
              child: _buildActionButton(Icons.swap_horiz, 'Transférer', () {
            Navigator.pushNamed(context, AppRoutes.transfer);
          })),
          const SizedBox(width: 12),
          Expanded(
              child: _buildActionButton(Icons.receipt_long, 'Historique', () {
            Navigator.pushNamed(context, AppRoutes.history);
          })),
          const SizedBox(width: 12),
          Expanded(
              child:
                  _buildActionButton(Icons.notifications_active, 'Alertes', () {
            Navigator.pushNamed(context, AppRoutes.notifications);
          })),
        ],
      ),
    );
  }

  Widget _buildActionButton(IconData icon, String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: const Color(0xFFF2F4F6),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: const Color(0xFF0047AB).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: const Color(0xFF00327D), size: 24),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: Color(0xFF191C1E),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentActivities() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Activités Récentes',
                style: TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF191C1E),
                ),
              ),
              TextButton(
                onPressed: () {
                  Navigator.pushNamed(context, AppRoutes.history);
                },
                child: const Text(
                  'Tout voir',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF00327D),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Consumer<TransactionViewModel>(
            builder: (context, transVM, _) {
              final transactions = transVM.transactions.take(3).toList();

              if (transactions.isEmpty) {
                return _buildEmptyTransactions();
              }

              return Column(
                children: transactions
                    .map((trans) => _buildTransactionItem(
                          _getIconForType(trans.type),
                          trans.type == 'transfert' && trans.description.isEmpty
                              ? 'Transfert'
                              : (trans.description.isNotEmpty
                                  ? trans.description
                                  : _getTypeLabel(trans.type)),
                          _formatDate(trans.date),
                          trans.montant,
                          trans.type == 'depot' ||
                              trans.type == 'virement_recu',
                        ))
                    .toList(),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyTransactions() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Center(
        child: Text(
          'Aucune transaction récente',
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 14,
            color: Color(0xFF434653),
          ),
        ),
      ),
    );
  }

  IconData _getIconForType(String type) {
    switch (type) {
      case 'achat':
        return Icons.shopping_bag;
      case 'virement_envoye':
        return Icons.send;
      case 'virement_recu':
        return Icons.person_add;
      case 'facture':
        return Icons.electric_bolt;
      case 'depot':
        return Icons.account_balance;
      default:
        return Icons.attach_money;
    }
  }

  String _getTypeLabel(String type) {
    switch (type) {
      case 'transfert':
        return 'Transfert';
      case 'depot':
        return 'Dépôt';
      case 'retrait':
        return 'Retrait';
      case 'virement_envoye':
        return 'Virement envoyé';
      case 'virement_recu':
        return 'Virement reçu';
      case 'facture':
        return 'Facture';
      case 'achat':
        return 'Achat';
      default:
        return 'Transaction';
    }
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);

    if (diff.inDays == 0) {
      return 'Aujourd\'hui, ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
    } else if (diff.inDays == 1) {
      return 'Hier, ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
    } else {
      return '${date.day} Mai ${date.year}';
    }
  }

  Widget _buildTransactionItem(IconData icon, String title, String date,
      double montant, bool isPositive) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: const Color(0xFFE6E8EA),
              borderRadius: BorderRadius.circular(22),
            ),
            child: Icon(icon, color: const Color(0xFF4E5E85), size: 22),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF191C1E),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  date,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 11,
                    color: Color(0xFF434653),
                  ),
                ),
              ],
            ),
          ),
          Text(
            '${isPositive ? '+' : '-'} ${montant.toStringAsFixed(0)} F',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: isPositive
                  ? const Color(0xFF00327D)
                  : const Color(0xFFBA1A1A),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureSpotlight() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
      child: Container(
        height: MediaQuery.of(context).size.height < 700 ? 100 : 120,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF00327D), Color(0xFF0047AB)],
          ),
          borderRadius: BorderRadius.circular(24),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Text(
                      'SÉCURITÉ',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        letterSpacing: 1,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Compte sécurisé',
                    style: TextStyle(
                      fontFamily: 'Manrope',
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Vos fonds sont protégés',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 12,
                      color: Colors.white.withValues(alpha: 0.8),
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.shield_outlined,
              size: 64,
              color: Colors.white.withValues(alpha: 0.4),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomNavBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.9),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 24,
            offset: const Offset(0, -8),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildNavItem(Icons.dashboard, 'Accueil', true, () {}),
          _buildNavItem(Icons.receipt_long, 'Historique', false, () {
            Navigator.pushNamed(context, AppRoutes.history);
          }),
          _buildNavItem(Icons.swap_horiz, 'Transférer', false, () {
            Navigator.pushNamed(context, AppRoutes.transfer);
          }),
          _buildNavItem(Icons.person, 'Profil', false, () {
            Navigator.pushNamed(context, AppRoutes.profile);
          }),
        ],
      ),
    );
  }

  Widget _buildNavItem(
      IconData icon, String label, bool isActive, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? const Color(0xFFF2F4F6) : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color:
                  isActive ? const Color(0xFF00327D) : const Color(0xFFC3C6D5),
              size: 24,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontFamily: 'Manrope',
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: isActive
                    ? const Color(0xFF00327D)
                    : const Color(0xFFC3C6D5),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
