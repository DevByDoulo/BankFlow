import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../services/security_audit_service.dart';
import '../../core/constants.dart';

class SecurityLogsScreen extends StatefulWidget {
  const SecurityLogsScreen({super.key});

  @override
  State<SecurityLogsScreen> createState() => _SecurityLogsScreenState();
}

class _SecurityLogsScreenState extends State<SecurityLogsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final SecurityAuditService _auditService = SecurityAuditService();
  final DateFormat _dateFormat = DateFormat('dd MMM yyyy');
  final DateFormat _timeFormat = DateFormat('HH:mm');

  List<SecurityLogModel> _logs = [];
  bool _isLoading = true;
  String? _errorMessage;

  final List<Map<String, String>> _filters = [
    {'key': 'all', 'label': 'Tout'},
    {'key': 'connexion', 'label': 'Connexions'},
    {'key': 'echec_connexion', 'label': 'Échecs'},
    {'key': 'compte_cree', 'label': 'Créations'},
    {'key': 'compte_suspendu', 'label': 'Suspensions'},
    {'key': 'transfert', 'label': 'Transferts'},
  ];

  String _selectedFilter = 'all';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadLogs();
  }

  Future<void> _loadLogs() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final logs = _selectedFilter == 'all'
          ? await _auditService.getLogs()
          : await _auditService.getLogsByType(_selectedFilter);

      setState(() {
        _logs = logs;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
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
      appBar: AppBar(
        backgroundColor: const Color(0xFF00327D),
        foregroundColor: Colors.white,
        title: const Text(
          'Journaux de Sécurité',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        elevation: 0,
      ),
      body: Column(
        children: [
          _buildFilters(),
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: Color(0xFF00327D)),
                  )
                : _logs.isEmpty
                    ? _buildEmptyState()
                    : _buildLogsList(),
          ),
        ],
      ),
    );
  }

  Widget _buildFilters() {
    return Container(
      color: Colors.white,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: _filters.map((filter) {
            final isSelected = _selectedFilter == filter['key'];
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: FilterChip(
                label: Text(filter['label']!),
                selected: isSelected,
                onSelected: (selected) {
                  setState(() {
                    _selectedFilter = filter['key']!;
                  });
                  _loadLogs();
                },
                selectedColor: const Color(0xFF00327D).withValues(alpha: 0.2),
                checkmarkColor: const Color(0xFF00327D),
                labelStyle: TextStyle(
                  color: isSelected
                      ? const Color(0xFF00327D)
                      : const Color(0xFF737784),
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildLogsList() {
    return RefreshIndicator(
      onRefresh: _loadLogs,
      color: const Color(0xFF00327D),
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _logs.length,
        itemBuilder: (context, index) {
          final log = _logs[index];
          return _buildLogItem(log);
        },
      ),
    );
  }

  Widget _buildLogItem(SecurityLogModel log) {
    final iconData = _getIconForEventType(log.eventType);
    final iconColor = _getColorForEventType(log.eventType);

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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(iconData, color: iconColor, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  log.description,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    color: Color(0xFF1A1A1A),
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(
                      Icons.person_outline,
                      size: 14,
                      color: Colors.grey.shade500,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      log.userName,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Icon(
                      Icons.access_time,
                      size: 14,
                      color: Colors.grey.shade400,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${_dateFormat.format(log.timestamp)} à ${_timeFormat.format(log.timestamp)}',
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey.shade500,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              _getEventTypeLabel(log.eventType),
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: iconColor,
              ),
            ),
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
            Icons.security_outlined,
            size: 80,
            color: Colors.grey.shade300,
          ),
          const SizedBox(height: 16),
          const Text(
            'Aucun journal',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Color(0xFF737784),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Les événements de sécurité apparaîtront ici',
            style: TextStyle(
              fontSize: 14,
              color: Color(0xFF737784),
            ),
          ),
        ],
      ),
    );
  }

  IconData _getIconForEventType(String eventType) {
    switch (eventType) {
      case 'connexion':
        return Icons.login;
      case 'deconnexion':
        return Icons.logout;
      case 'echec_connexion':
        return Icons.warning_amber_outlined;
      case 'mot_passe_change':
        return Icons.lock_outline;
      case 'compte_cree':
        return Icons.person_add_outlined;
      case 'compte_suspendu':
        return Icons.pause_circle_outline;
      case 'compte_reactive':
        return Icons.play_circle_outline;
      case 'compte_supprime':
        return Icons.delete_outline;
      case 'transfert':
        return Icons.swap_horiz;
      case 'gros_transfert':
        return Icons.warning_amber_rounded;
      default:
        return Icons.info_outline;
    }
  }

  Color _getColorForEventType(String eventType) {
    switch (eventType) {
      case 'connexion':
        return AppConstants.successColor;
      case 'deconnexion':
        return const Color(0xFF737784);
      case 'echec_connexion':
        return AppConstants.errorColor;
      case 'mot_passe_change':
        return const Color(0xFF00327D);
      case 'compte_cree':
        return AppConstants.successColor;
      case 'compte_suspendu':
        return AppConstants.warningColor;
      case 'compte_reactive':
        return AppConstants.successColor;
      case 'compte_supprime':
        return AppConstants.errorColor;
      case 'transfert':
        return const Color(0xFF00327D);
      case 'gros_transfert':
        return AppConstants.warningColor;
      default:
        return const Color(0xFF737784);
    }
  }

  String _getEventTypeLabel(String eventType) {
    switch (eventType) {
      case 'connexion':
        return 'CONNEXION';
      case 'deconnexion':
        return 'DECONNEXION';
      case 'echec_connexion':
        return 'ECHEC';
      case 'mot_passe_change':
        return 'MOT DE PASSE';
      case 'compte_cree':
        return 'CREATION';
      case 'compte_suspendu':
        return 'SUSPENSION';
      case 'compte_reactive':
        return 'REACTIVATION';
      case 'compte_supprime':
        return 'SUPPRESSION';
      case 'transfert':
        return 'TRANSFERT';
      case 'gros_transfert':
        return 'GROS TRANSFERT';
      default:
        return eventType.toUpperCase();
    }
  }
}
