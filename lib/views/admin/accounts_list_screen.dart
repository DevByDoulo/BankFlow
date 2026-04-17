import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../core/routes.dart';
import '../../core/constants.dart';
import '../../viewmodels/account_viewmodel.dart';
import '../../models/account_model.dart';

class AccountsListScreen extends StatefulWidget {
  const AccountsListScreen({super.key});

  @override
  State<AccountsListScreen> createState() => _AccountsListScreenState();
}

class _AccountsListScreenState extends State<AccountsListScreen> {
  final _searchController = TextEditingController();
  String _selectedFilter = 'all';
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F9FC),
      body: Column(
        children: [
          // Header with gradient
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF00327D), Color(0xFF0047AB)],
              ),
            ),
            child: SafeArea(
              child: Column(
                children: [
                  // Top bar
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                    child: Row(
                      children: [
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon:
                              const Icon(Icons.arrow_back, color: Colors.white),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Comptes clients',
                                style: TextStyle(
                                  fontFamily: 'Manrope',
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Consumer<AccountViewModel>(
                                builder: (context, accountVM, _) {
                                  final total = NumberFormat.currency(
                                          symbol: '', decimalDigits: 0)
                                      .format(accountVM.totalBalance);
                                  return Text(
                                    '${accountVM.allAccounts.length} comptes • $total FCFA',
                                    style: const TextStyle(
                                      fontFamily: 'Inter',
                                      fontSize: 11,
                                      color: Color(0xCCFFFFFF),
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _buildHeaderButton(
                              icon: Icons.tune_outlined,
                              onPressed: _showFilterBottomSheet,
                            ),
                            const SizedBox(width: 6),
                            _buildHeaderButton(
                              icon: Icons.refresh_outlined,
                              onPressed: () => context
                                  .read<AccountViewModel>()
                                  .loadAllAccounts(),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // Search & Stats Card
                  Consumer<AccountViewModel>(
                    builder: (context, accountVM, _) {
                      return Container(
                        margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.06),
                              blurRadius: 16,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            TextField(
                              controller: _searchController,
                              textInputAction: TextInputAction.search,
                              decoration: InputDecoration(
                                hintText: 'Rechercher nom, compte ou email…',
                                hintStyle: const TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: 13,
                                  color: Color(0xFF737784),
                                ),
                                prefixIcon: const Icon(Icons.search,
                                    color: Color(0xFF00327D), size: 18),
                                suffixIcon: _searchController.text.isNotEmpty
                                    ? IconButton(
                                        onPressed: () {
                                          _searchController.clear();
                                          setState(() {});
                                        },
                                        icon: const Icon(Icons.clear,
                                            size: 16, color: Color(0xFF737784)),
                                      )
                                    : null,
                                filled: true,
                                fillColor: const Color(0xFFF8FAFC),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  borderSide: BorderSide.none,
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  borderSide: const BorderSide(
                                      color: Color(0xFF00327D), width: 1.5),
                                ),
                                contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 12),
                              ),
                              onChanged: (value) => setState(() {}),
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                Expanded(
                                  child: _buildStatBox(
                                    icon: Icons.wallet,
                                    value: NumberFormat.currency(
                                            symbol: '', decimalDigits: 0)
                                        .format(accountVM.totalBalance),
                                    label: 'Solde total',
                                    color: const Color(0xFF00327D),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: _buildStatBox(
                                    icon: Icons.check_circle,
                                    value: accountVM.activeAccountsCount
                                        .toString(),
                                    label: 'Actifs',
                                    color: AppConstants.successColor,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: _buildStatBox(
                                    icon: Icons.people,
                                    value:
                                        accountVM.allAccounts.length.toString(),
                                    label: 'Total',
                                    color: const Color(0xFF737784),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          // Accounts List
          Expanded(
            child: _buildAccountsList(),
          ),
        ],
      ),
      floatingActionButton: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth < 400) {
            return FloatingActionButton(
              onPressed: () =>
                  Navigator.pushNamed(context, AppRoutes.createAccount),
              backgroundColor: const Color(0xFF00327D),
              elevation: 8,
              child: const Icon(Icons.add, color: Colors.white, size: 28),
            );
          } else {
            return FloatingActionButton.extended(
              onPressed: () =>
                  Navigator.pushNamed(context, AppRoutes.createAccount),
              backgroundColor: const Color(0xFF00327D),
              elevation: 8,
              icon: const Icon(Icons.add, color: Colors.white, size: 18),
              label: const Text(
                'Nouveau compte',
                style: TextStyle(
                  fontFamily: 'Manrope',
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            );
          }
        },
      ),
    );
  }

  Widget _buildHeaderButton({
    required IconData icon,
    required VoidCallback onPressed,
  }) {
    return Material(
      color: Colors.white.withValues(alpha: 0.15),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Icon(icon, size: 18, color: Colors.white),
        ),
      ),
    );
  }

  Widget _buildStatBox({
    required IconData icon,
    required String value,
    required String label,
    required Color color,
  }) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final fontSize = constraints.maxWidth < 250 ? 16.0 : 18.0;
        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: color.withValues(alpha: 0.12)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(icon, size: 14, color: color),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      label,
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 11,
                        color: Color(0xFF737784),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  value,
                  style: TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: fontSize,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF191C1E),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAccountsList() {
    return Consumer<AccountViewModel>(
      builder: (context, accountVM, _) {
        if (accountVM.isLoading && accountVM.allAccounts.isEmpty) {
          return _buildShimmerList();
        }

        final searchQuery = _searchController.text.toLowerCase();
        var filteredAccounts = accountVM.allAccounts.where((account) {
          if (_selectedFilter != 'all' && account.statut != _selectedFilter)
            return false;
          if (searchQuery.isNotEmpty) {
            final nom = account.nom.toLowerCase();
            final email = account.email.toLowerCase();
            final numero = account.numeroCompte.toLowerCase();
            return nom.contains(searchQuery) ||
                email.contains(searchQuery) ||
                numero.contains(searchQuery);
          }
          return true;
        }).toList();

        filteredAccounts.sort((a, b) => b.createdAt.compareTo(a.createdAt));

        if (filteredAccounts.isEmpty && !accountVM.isLoading) {
          return _buildEmptyState(
              searchQuery.isNotEmpty || _selectedFilter != 'all');
        }

        return RefreshIndicator(
          onRefresh: () async => accountVM.loadAllAccounts(),
          child: ListView.builder(
            controller: _scrollController,
            padding: const EdgeInsets.only(bottom: 100),
            physics: const AlwaysScrollableScrollPhysics(),
            itemCount: filteredAccounts.length,
            itemBuilder: (context, index) {
              final account = filteredAccounts[index];
              return _AccountCard(
                account: account,
                onTap: () => _handleAccountTap(context, account),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildShimmerList() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: 4,
      itemBuilder: (context, index) => _buildShimmerCard(),
    );
  }

  Widget _buildShimmerCard() {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      height: MediaQuery.of(context).size.height < 600 ? 120 : 160,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
      ),
      child: const Center(
        child: CircularProgressIndicator(strokeWidth: 2),
      ),
    );
  }

  Widget _buildEmptyState(bool hasFilters) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 400),
            child: Container(
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    const Color(0xFF00327D).withValues(alpha: 0.05),
                    const Color(0xFF0052CC).withValues(alpha: 0.03),
                  ],
                  begin: Alignment.center,
                  end: Alignment.bottomRight,
                ),
                shape: BoxShape.circle,
              ),
              child: Icon(
                hasFilters ? Icons.search_off : Icons.inbox,
                size: 72,
                color: const Color(0xFF00327D).withValues(alpha: 0.25),
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            hasFilters ? 'Aucun résultat' : 'Aucun compte enregistré',
            style: const TextStyle(
              fontFamily: 'Manrope',
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: Color(0xFF191C1E),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            hasFilters
                ? 'Essayez avec d\'autres critères.'
                : 'Commencez par créer votre premier compte.',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 15,
              color: Color(0xFF434653),
            ),
          ),
        ],
      ),
    );
  }

  void _handleAccountTap(BuildContext context, AccountModel account) {
    Navigator.pushNamed(
      context,
      AppRoutes.accountManagement,
      arguments: account.id,
    );
  }

  void _showFilterBottomSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => _FilterBottomSheet(
        selectedFilter: _selectedFilter,
        onFilterChanged: (value) {
          setState(() {
            _selectedFilter = value;
          });
        },
      ),
    );
  }
}

// ─── Account Card ────────────────────────────────────────────────────────────
class _AccountCard extends StatelessWidget {
  final AccountModel account;
  final VoidCallback onTap;
  const _AccountCard({required this.account, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final statusColor = _getStatusColor(account.statut);
    final statusGradient = _getStatusGradient(account.statut);

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
        border: Border.all(
          color: account.statut == 'actif'
              ? statusColor.withValues(alpha: 0.15)
              : const Color(0xFFE6E8EA),
          width: 1,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(22),
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header: Avatar + Name + Status
                Row(
                  children: [
                    Stack(
                      children: [
                        Container(
                          width: 60,
                          height: 60,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFF00327D), Color(0xFF0052CC)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(18),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF00327D)
                                    .withValues(alpha: 0.2),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: const Icon(Icons.person,
                              color: Colors.white, size: 28),
                        ),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: Container(
                            padding: const EdgeInsets.all(3),
                            decoration: const BoxDecoration(
                                color: Colors.white, shape: BoxShape.circle),
                            child: Container(
                              width: 16,
                              height: 16,
                              decoration: BoxDecoration(
                                color: statusColor,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(_getStatusIcon(account.statut),
                                  size: 9, color: Colors.white),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  account.nom.isNotEmpty
                                      ? account.nom
                                      : 'Client ${account.userId.substring(0, 8)}',
                                  style: const TextStyle(
                                    fontFamily: 'Manrope',
                                    fontSize: 17,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF191C1E),
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Icon(Icons.credit_card,
                                  size: 13, color: const Color(0xFF737784)),
                              const SizedBox(width: 6),
                              Text(
                                'Acc: ${account.numeroCompte}',
                                style: const TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                  color: Color(0xFF737784),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        gradient: statusGradient,
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [
                          BoxShadow(
                              color: statusColor.withValues(alpha: 0.2),
                              blurRadius: 8,
                              offset: const Offset(0, 3)),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(_getStatusIcon(account.statut),
                              size: 11, color: Colors.white),
                          const SizedBox(width: 4),
                          Text(
                            _getStatusText(account.statut),
                            style: const TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // Balance + Actions
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFFE0E4E8)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Solde disponible',
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 11,
                                color: Color(0xFF737784),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.baseline,
                              textBaseline: TextBaseline.ideographic,
                              children: [
                                Text(
                                  NumberFormat.currency(
                                          symbol: '', decimalDigits: 0)
                                      .format(account.solde),
                                  style: const TextStyle(
                                    fontFamily: 'Manrope',
                                    fontSize: 22,
                                    fontWeight: FontWeight.w800,
                                    color: Color(0xFF00327D),
                                    letterSpacing: -0.5,
                                  ),
                                ),
                                const SizedBox(width: 2),
                                const Text(
                                  'FCFA',
                                  style: TextStyle(
                                    fontFamily: 'Manrope',
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF00327D),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    _buildActionButton(
                      icon: Icons.visibility_outlined,
                      color: const Color(0xFF00327D),
                      tooltip: 'Détails',
                      onTap: () => Navigator.pushNamed(
                        context,
                        AppRoutes.accountManagement,
                        arguments: account.id,
                      ),
                    ),
                    if (account.statut == 'actif')
                      _buildActionButton(
                        icon: Icons.pause_circle_outlined,
                        color: const Color(0xFFBA1A1A),
                        tooltip: 'Suspendre',
                        onTap: () =>
                            _showStatusDialog(context, account, 'inactif'),
                      )
                    else if (account.statut == 'inactif')
                      _buildActionButton(
                        icon: Icons.play_circle_outlined,
                        color: AppConstants.successColor,
                        tooltip: 'Activer',
                        onTap: () =>
                            _showStatusDialog(context, account, 'actif'),
                      ),
                    _buildActionButton(
                      icon: Icons.delete_outlined,
                      color: const Color(0xFFBA1A1A),
                      tooltip: 'Supprimer',
                      onTap: () => _showDeleteDialog(context, account),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                // Info bar
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF0F3F5),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.calendar_today,
                              size: 11, color: const Color(0xFF737784)),
                          const SizedBox(width: 4),
                          Text(
                            DateFormat('dd/MM/yyyy').format(account.createdAt),
                            style: const TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 11,
                              color: Color(0xFF434653),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF0F3F5),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.business,
                              size: 11, color: const Color(0xFF737784)),
                          const SizedBox(width: 4),
                          Text(
                            account.agence,
                            style: const TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 11,
                              color: Color(0xFF434653),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required Color color,
    required String tooltip,
    required VoidCallback onTap,
  }) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border:
                  Border.all(color: color.withValues(alpha: 0.25), width: 1),
            ),
            child: Icon(icon, size: 18, color: color),
          ),
        ),
      ),
    );
  }

  Future<void> _showStatusDialog(
      BuildContext context, AccountModel account, String newStatus) async {
    final isActivating = newStatus == 'actif';
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        icon: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: (isActivating
                    ? AppConstants.successColor
                    : const Color(0xFFBA1A1A))
                .withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(
            isActivating ? Icons.play_arrow : Icons.pause,
            color: isActivating
                ? AppConstants.successColor
                : const Color(0xFFBA1A1A),
            size: 28,
          ),
        ),
        title: Text(
          isActivating ? 'Activer ce compte ?' : 'Suspendre ce compte ?',
          style: const TextStyle(
            fontFamily: 'Manrope',
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: Color(0xFF191C1E),
          ),
        ),
        content: Text(
          isActivating
              ? 'Le compte sera activé et le client pourra à nouveau accéder à tous les services.'
              : 'Le compte sera suspendu. Le client ne pourra plus effectuer de transactions.',
          style: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 15,
            color: Color(0xFF434653),
            height: 1.5,
          ),
        ),
        actionsAlignment: MainAxisAlignment.spaceBetween,
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Annuler')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              context
                  .read<AccountViewModel>()
                  .updateAccountStatus(account.id, newStatus);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: isActivating
                  ? AppConstants.successColor
                  : const Color(0xFFBA1A1A),
              foregroundColor: Colors.white,
            ),
            child: Text(isActivating ? 'Activer' : 'Suspendre'),
          ),
        ],
      ),
    );
  }

  Future<void> _showDeleteDialog(
      BuildContext context, AccountModel account) async {
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        icon: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFFBA1A1A).withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.warning, color: Color(0xFFBA1A1A), size: 28),
        ),
        title: const Text(
          'Supprimer ce compte ?',
          style: TextStyle(
            fontFamily: 'Manrope',
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: Color(0xFF191C1E),
          ),
        ),
        content: Text(
          'Suppression définitive du compte ${account.numeroCompte}',
          style: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 15,
            color: Color(0xFF434653),
          ),
        ),
        actionsAlignment: MainAxisAlignment.spaceBetween,
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Annuler')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              context.read<AccountViewModel>().deleteAccount(account.id);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFBA1A1A),
              foregroundColor: Colors.white,
            ),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
  }

  LinearGradient _getStatusGradient(String statut) {
    switch (statut) {
      case 'actif':
        return const LinearGradient(
            colors: [Color(0xFF166534), Color(0xFF22C55E)]);
      case 'inactif':
        return const LinearGradient(
            colors: [Color(0xFFBA1A1A), Color(0xFFEF4444)]);
      case 'pending':
        return const LinearGradient(
            colors: [Color(0xFF92400E), Color(0xFFF59E0B)]);
      default:
        return const LinearGradient(
            colors: [Color(0xFF6B7280), Color(0xFF9CA3AF)]);
    }
  }

  Color _getStatusColor(String statut) {
    switch (statut) {
      case 'actif':
        return AppConstants.successColor;
      case 'inactif':
        return AppConstants.errorColor;
      case 'pending':
        return AppConstants.warningColor;
      default:
        return const Color(0xFF737784);
    }
  }

  IconData _getStatusIcon(String statut) {
    switch (statut) {
      case 'actif':
        return Icons.check;
      case 'inactif':
        return Icons.pause;
      case 'pending':
        return Icons.pending;
      default:
        return Icons.help_outline;
    }
  }

  String _getStatusText(String statut) {
    switch (statut) {
      case 'actif':
        return AppTexts.statusActive;
      case 'inactif':
        return AppTexts.statusInactive;
      case 'pending':
        return AppTexts.statusPending;
      default:
        return statut.toUpperCase();
    }
  }
}

// ─── Filter Bottom Sheet ──────────────────────────────────────────────────────
class _FilterBottomSheet extends StatelessWidget {
  final String selectedFilter;
  final Function(String) onFilterChanged;

  const _FilterBottomSheet({
    required this.selectedFilter,
    required this.onFilterChanged,
  });

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    return Container(
      height: screenHeight < 600 ? 300 : 400,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        children: [
          Container(
            height: 4,
            width: 40,
            margin: const EdgeInsets.only(top: 12, bottom: 8),
            decoration: BoxDecoration(
              color: const Color(0xFFE6E8EA),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const Text(
            'Filtrer les comptes',
            style: TextStyle(
              fontFamily: 'Manrope',
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: Color(0xFF191C1E),
            ),
          ),
          const SizedBox(height: 24),
          ...['all', 'actif', 'pending', 'inactif'].map((filter) => ListTile(
                dense: true,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
                leading: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: selectedFilter == filter
                        ? _getFilterColor(filter).withValues(alpha: 0.1)
                        : Colors.transparent,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(_getFilterIcon(filter),
                      size: 20,
                      color: selectedFilter == filter
                          ? _getFilterColor(filter)
                          : const Color(0xFF737784)),
                ),
                title: Text(
                  _getFilterLabel(filter),
                  style: const TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF191C1E),
                  ),
                ),
                trailing: selectedFilter == filter
                    ? Icon(Icons.check_circle,
                        color: _getFilterColor(filter), size: 20)
                    : null,
                onTap: () => onFilterChanged(filter),
              )),
          const Spacer(),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00327D),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                  minimumSize: const Size.fromHeight(52),
                ),
                child: const Text(
                  'Appliquer le filtre',
                  style: TextStyle(
                      fontFamily: 'Manrope', fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  IconData _getFilterIcon(String filter) {
    switch (filter) {
      case 'all':
        return Icons.view_agenda;
      case 'actif':
        return Icons.check_circle;
      case 'pending':
        return Icons.pending;
      case 'inactif':
        return Icons.pause_circle;
      default:
        return Icons.help_outline;
    }
  }

  Color _getFilterColor(String filter) {
    switch (filter) {
      case 'all':
        return const Color(0xFF00327D);
      case 'actif':
        return AppConstants.successColor;
      case 'pending':
        return AppConstants.warningColor;
      case 'inactif':
        return AppConstants.errorColor;
      default:
        return const Color(0xFF737784);
    }
  }

  String _getFilterLabel(String filter) {
    switch (filter) {
      case 'all':
        return 'Tous les comptes';
      case 'actif':
        return AppTexts.statusActive;
      case 'pending':
        return AppTexts.statusPending;
      case 'inactif':
        return AppTexts.statusInactive;
      default:
        return 'Inconnu';
    }
  }
}

// ─── Shimmer Loading ──────────────────────────────────────────────────────────
class _BuildShimmerList extends StatelessWidget {
  const _BuildShimmerList();

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: 4,
      itemBuilder: (context, index) => _BuildShimmerCard(),
    );
  }
}

class _BuildShimmerCard extends StatelessWidget {
  const _BuildShimmerCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      height: 160,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
      ),
      child: const Center(
        child: CircularProgressIndicator(strokeWidth: 2),
      ),
    );
  }
}
