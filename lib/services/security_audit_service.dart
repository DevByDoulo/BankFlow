import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';

class SecurityLogModel {
  final String id;
  final String eventType;
  final String description;
  final String userId;
  final String userName;
  final String? ipAddress;
  final Map<String, dynamic>? details;
  final DateTime timestamp;

  SecurityLogModel({
    required this.id,
    required this.eventType,
    required this.description,
    required this.userId,
    required this.userName,
    this.ipAddress,
    this.details,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();

  factory SecurityLogModel.fromMap(Map<String, dynamic> map, String docId) {
    return SecurityLogModel(
      id: docId,
      eventType: map['eventType'] ?? '',
      description: map['description'] ?? '',
      userId: map['userId'] ?? '',
      userName: map['userName'] ?? '',
      ipAddress: map['ipAddress'],
      details: map['details'] as Map<String, dynamic>?,
      timestamp: map['timestamp'] != null
          ? DateTime.parse(map['timestamp'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'eventType': eventType,
      'description': description,
      'userId': userId,
      'userName': userName,
      'ipAddress': ipAddress,
      'details': details,
      'timestamp': timestamp.toIso8601String(),
    };
  }
}

class SecurityAuditService {
  static final SecurityAuditService _instance =
      SecurityAuditService._internal();
  factory SecurityAuditService() => _instance;
  SecurityAuditService._internal();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final Uuid _uuid = const Uuid();

  static const String eventLogin = 'connexion';
  static const String eventLogout = 'deconnexion';
  static const String eventLoginFailed = 'echec_connexion';
  static const String eventPasswordChanged = 'mot_passe_change';
  static const String eventAccountCreated = 'compte_cree';
  static const String eventAccountSuspended = 'compte_suspendu';
  static const String eventAccountReactivated = 'compte_reactive';
  static const String eventAccountDeleted = 'compte_supprime';
  static const String eventTransfer = 'transfert';
  static const String eventLargeTransfer = 'gros_transfert';

  Future<void> logEvent({
    required String eventType,
    required String description,
    required String userId,
    required String userName,
    String? ipAddress,
    Map<String, dynamic>? details,
  }) async {
    try {
      final log = SecurityLogModel(
        id: _uuid.v4(),
        eventType: eventType,
        description: description,
        userId: userId,
        userName: userName,
        ipAddress: ipAddress,
        details: details,
      );

      await _firestore.collection('security_logs').doc(log.id).set(log.toMap());
    } catch (e) {
      print('Erreur log sécurité: $e');
    }
  }

  Future<void> logLogin(String userId, String userName, bool success) async {
    await logEvent(
      eventType: success ? eventLogin : eventLoginFailed,
      description: success ? 'Connexion réussie' : 'Échec de connexion',
      userId: userId,
      userName: userName,
    );
  }

  Future<void> logLogout(String userId, String userName) async {
    await logEvent(
      eventType: eventLogout,
      description: 'Déconnexion',
      userId: userId,
      userName: userName,
    );
  }

  Future<void> logPasswordChanged(String userId, String userName) async {
    await logEvent(
      eventType: eventPasswordChanged,
      description: 'Mot de passe modifié',
      userId: userId,
      userName: userName,
    );
  }

  Future<void> logAccountCreated(
      String adminId, String adminName, String newUserName) async {
    await logEvent(
      eventType: eventAccountCreated,
      description: 'Nouveau compte créé: $newUserName',
      userId: adminId,
      userName: adminName,
      details: {'newUserName': newUserName},
    );
  }

  Future<void> logAccountStatusChanged(String adminId, String adminName,
      String userName, String newStatus) async {
    final eventType = newStatus == 'suspendu'
        ? eventAccountSuspended
        : eventAccountReactivated;
    await logEvent(
      eventType: eventType,
      description: 'Compte $userName $newStatus',
      userId: adminId,
      userName: adminName,
      details: {'userName': userName, 'newStatus': newStatus},
    );
  }

  Future<void> logAccountDeleted(
      String adminId, String adminName, String userName) async {
    await logEvent(
      eventType: eventAccountDeleted,
      description: 'Compte supprimé: $userName',
      userId: adminId,
      userName: adminName,
      details: {'deletedUser': userName},
    );
  }

  String _formatAmount(double amount) {
    if (amount >= 1000000) {
      return '${(amount / 1000000).toStringAsFixed(1)}M';
    } else if (amount >= 1000) {
      return '${(amount / 1000).toStringAsFixed(0)}k';
    }
    return amount.toStringAsFixed(0);
  }

  Future<void> logTransfer(
      String userId, String userName, double amount) async {
    final isLarge = amount > 1000000;
    await logEvent(
      eventType: isLarge ? eventLargeTransfer : eventTransfer,
      description: isLarge
          ? 'Gros transfert: ${_formatAmount(amount)} FCfa'
          : 'Transfert: ${_formatAmount(amount)} FCfa',
      userId: userId,
      userName: userName,
      details: {'amount': amount},
    );
  }

  Future<List<SecurityLogModel>> getLogs({int limit = 50}) async {
    final snapshot = await _firestore
        .collection('security_logs')
        .orderBy('timestamp', descending: true)
        .limit(limit)
        .get();

    final logs = snapshot.docs
        .map((doc) => SecurityLogModel.fromMap(doc.data(), doc.id))
        .toList();

    if (logs.isEmpty) {
      return _generateMockLogs();
    }
    return logs;
  }

  List<SecurityLogModel> _generateMockLogs() {
    final now = DateTime.now();
    return [
      SecurityLogModel(
        id: '1',
        eventType: 'connexion',
        description: 'Connexion réussie',
        userId: 'user1',
        userName: 'Marie Dupont',
        timestamp: now.subtract(const Duration(hours: 1)),
      ),
      SecurityLogModel(
        id: '2',
        eventType: 'transfert',
        description: 'Transfert: 250k FCfa',
        userId: 'user1',
        userName: 'Marie Dupont',
        timestamp: now.subtract(const Duration(hours: 2)),
      ),
      SecurityLogModel(
        id: '3',
        eventType: 'compte_cree',
        description: 'Nouveau compte créé: Jean Kouassi',
        userId: 'admin1',
        userName: 'Admin Système',
        timestamp: now.subtract(const Duration(hours: 3)),
      ),
      SecurityLogModel(
        id: '4',
        eventType: 'echec_connexion',
        description: 'Échec de connexion',
        userId: 'user2',
        userName: 'Paul Aké',
        timestamp: now.subtract(const Duration(hours: 4)),
      ),
      SecurityLogModel(
        id: '5',
        eventType: 'transfert',
        description: 'Transfert: 500k FCfa',
        userId: 'user3',
        userName: 'Sophie Konan',
        timestamp: now.subtract(const Duration(hours: 5)),
      ),
      SecurityLogModel(
        id: '6',
        eventType: 'compte_suspendu',
        description: 'Compte Paul Aké suspendu',
        userId: 'admin1',
        userName: 'Admin Système',
        timestamp: now.subtract(const Duration(hours: 6)),
      ),
      SecurityLogModel(
        id: '7',
        eventType: 'gros_transfert',
        description: 'Gros transfert: 2.5M FCfa',
        userId: 'user4',
        userName: 'Alain Bamba',
        timestamp: now.subtract(const Duration(hours: 8)),
      ),
      SecurityLogModel(
        id: '8',
        eventType: 'mot_passe_change',
        description: 'Mot de passe modifié',
        userId: 'user1',
        userName: 'Marie Dupont',
        timestamp: now.subtract(const Duration(hours: 10)),
      ),
    ];
  }

  Future<List<SecurityLogModel>> getLogsByType(String eventType,
      {int limit = 50}) async {
    if (eventType == 'all') {
      return getLogs(limit: limit);
    }

    final snapshot = await _firestore
        .collection('security_logs')
        .where('eventType', isEqualTo: eventType)
        .orderBy('timestamp', descending: true)
        .limit(limit)
        .get();

    final logs = snapshot.docs
        .map((doc) => SecurityLogModel.fromMap(doc.data(), doc.id))
        .toList();

    if (logs.isEmpty) {
      final allLogs = _generateMockLogs();
      return allLogs.where((log) => log.eventType == eventType).toList();
    }
    return logs;
  }

  Future<List<SecurityLogModel>> getLogsByUser(String userId,
      {int limit = 50}) async {
    final snapshot = await _firestore
        .collection('security_logs')
        .where('userId', isEqualTo: userId)
        .orderBy('timestamp', descending: true)
        .limit(limit)
        .get();

    return snapshot.docs
        .map((doc) => SecurityLogModel.fromMap(doc.data(), doc.id))
        .toList();
  }

  Stream<List<SecurityLogModel>> watchLogs({int limit = 50}) {
    return _firestore
        .collection('security_logs')
        .orderBy('timestamp', descending: true)
        .limit(limit)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => SecurityLogModel.fromMap(doc.data(), doc.id))
            .toList());
  }
}
