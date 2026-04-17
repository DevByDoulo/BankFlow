import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';
import '../models/account_model.dart';
import '../services/real_auth_service.dart';
import '../core/constants.dart';

class AccountViewModel extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final Uuid _uuid = const Uuid();
  final RealAuthService _authService = RealAuthService();
  final Random _random = Random.secure();

  List<AccountModel> _accounts = [];
  List<AccountModel> _allAccounts = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<AccountModel> get accounts => _accounts;
  List<AccountModel> get allAccounts => _allAccounts;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  double get totalBalance =>
      _allAccounts.fold(0, (total, acc) => total + acc.solde);
  int get activeAccountsCount => _allAccounts
      .where((acc) => acc.statut == AppConstants.statusActif)
      .length;

  Future<void> loadAllAccounts() async {
    _isLoading = true;
    notifyListeners();

    try {
      final snapshot = await _firestore
          .collection('accounts')
          .orderBy('createdAt', descending: true)
          .get();

      // Collecter tous les userIds uniques
      final userIdSet = <String>{};
      for (var doc in snapshot.docs) {
        final uid = doc['userId'] as String?;
        if (uid != null && uid.isNotEmpty) userIdSet.add(uid);
      }
      final userIdList = userIdSet.toList();

      // Charger tous les users en chunks (whereIn limité à 10)
      final userMap = <String, Map<String, dynamic>>{};
      if (userIdList.isNotEmpty) {
        const chunkSize = 10;
        for (var i = 0; i < userIdList.length; i += chunkSize) {
          final end = (i + chunkSize < userIdList.length)
              ? i + chunkSize
              : userIdList.length;
          final chunk = userIdList.sublist(i, end);
          try {
            final userSnap = await _firestore
                .collection('users')
                .where(FieldPath.documentId, whereIn: chunk)
                .get();
            for (var userDoc in userSnap.docs) {
              userMap[userDoc.id] = userDoc.data();
            }
          } catch (e) {
            // whereIn peut échouer si un ID n'existe pas, on ignore
          }
        }
      }

      _allAccounts = snapshot.docs.map((doc) {
        final data = doc.data();
        final userId = data['userId'] as String? ?? '';
        final userData = userId.isNotEmpty ? userMap[userId] : null;
        return AccountModel.fromMapWithUser(data, doc.id, userData);
      }).toList();
    } catch (e) {
      _errorMessage = e.toString();
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadAccounts(String userId) async {
    _isLoading = true;
    notifyListeners();

    try {
      final snapshot = await _firestore
          .collection('accounts')
          .where('userId', isEqualTo: userId)
          .get();

      _accounts = snapshot.docs
          .map((doc) => AccountModel.fromMap(doc.data(), doc.id))
          .toList();
    } catch (e) {
      _errorMessage = e.toString();
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> createClientAccount({
    required String nom,
    required String email,
    required String telephone,
    required String typeCompte,
    required double soldeInitial,
    String agence = 'Dakar Main Hub',
    String devise = 'XOF',
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // 1. Créer utilisateur Firebase Auth avec mot de passe temporaire
      final tempPassword = _generateTemporaryPassword();
      final userCredential = await _authService.createUserWithEmailAndPassword(
        email: email,
        password: tempPassword,
      );
      final userId = userCredential.user!.uid;
      final accountId = _uuid.v4();
      final numeroCompte = _generateNumeroCompte();

      // 2. Créer document user dans Firestore (statut: pending)
      final userData = {
        'uid': userId,
        'nom': nom,
        'email': email,
        'telephone': telephone,
        'role': 'client',
        'statut': 'pending', // En attente de première connexion
        'mustChangePassword': true,
        'createdAt': Timestamp.fromDate(DateTime.now()),
      };

      // 3. Créer document account dans Firestore
      final accountData = {
        'id': accountId,
        'userId': userId,
        'numeroCompte': numeroCompte,
        'solde': soldeInitial,
        'typeCompte': typeCompte,
        'statut': AppConstants.statusActif,
        'createdAt': Timestamp.fromDate(DateTime.now()),
        'agence': agence,
        'devise': devise,
        'nom': nom,
        'email': email,
      };

      // 4. Envoyer email de réinitialisation (invitation)
      await _authService.sendPasswordResetEmail(email: email);

      // 5. Sauvegarder dans Firestore
      await _firestore.collection('users').doc(userId).set(userData);
      await _firestore.collection('accounts').doc(accountId).set(accountData);

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  String _generateNumeroCompte() {
    final timestamp = DateTime.now().millisecondsSinceEpoch.toString();
    final random = _uuid.v4().substring(0, 8).toUpperCase();
    return 'BF${timestamp.substring(5)}$random';
  }

  String _generateTemporaryPassword() {
    const chars =
        'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789!@#\$%^&*';
    return List.generate(12, (index) => chars[_random.nextInt(chars.length)])
        .join();
  }

  Future<bool> updateAccountStatus(String accountId, String newStatus) async {
    try {
      await _firestore
          .collection('accounts')
          .doc(accountId)
          .update({'statut': newStatus});

      // Update local list
      final index = _allAccounts.indexWhere((acc) => acc.id == accountId);
      if (index != -1) {
        _allAccounts[index] = AccountModel(
          id: _allAccounts[index].id,
          userId: _allAccounts[index].userId,
          numeroCompte: _allAccounts[index].numeroCompte,
          solde: _allAccounts[index].solde,
          typeCompte: _allAccounts[index].typeCompte,
          statut: newStatus,
          agence: _allAccounts[index].agence,
          devise: _allAccounts[index].devise,
          nom: _allAccounts[index].nom,
          email: _allAccounts[index].email,
          createdAt: _allAccounts[index].createdAt,
        );
      }

      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteAccount(String accountId) async {
    try {
      await _firestore.collection('accounts').doc(accountId).delete();

      _allAccounts.removeWhere((acc) => acc.id == accountId);
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }
}
