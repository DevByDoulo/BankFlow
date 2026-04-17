import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';
import '../services/real_auth_service.dart';
import '../core/session_manager.dart';

class AuthViewModel extends ChangeNotifier {
  late final RealAuthService _authService;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  UserModel? _user;
  bool _isLoading = false;
  String? _errorMessage;
  String _email = '';
  String _password = '';

  UserModel? get user => _user;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get email => _email;
  String get password => _password;

  AuthViewModel() {
    _authService = RealAuthService();
  }

  void setEmail(String value) {
    _email = value;
    notifyListeners();
  }

  void setPassword(String value) {
    _password = value;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  String? validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'L\'email est requis';
    }
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(value)) {
      return 'Email invalide';
    }
    return null;
  }

  String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Le mot de passe est requis';
    }
    if (value.length < 6) {
      return 'Le mot de passe doit contenir au moins 6 caractères';
    }
    return null;
  }

  Future<bool> signIn() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final userData = await _authService.signInWithEmail(_email, _password);
      if (userData != null) {
        _user = UserModel.fromMap(userData, userData['uid']);
        UserSession().setUser(_user!);
      }
      _isLoading = false;
      notifyListeners();
      return _user != null;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  Future<bool> signInWithGoogle() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final userData = await _authService.signInWithGoogle();
      if (userData != null) {
        _user = UserModel.fromMap(userData, userData['uid']);
        UserSession().setUser(_user!);
      }
      _isLoading = false;
      notifyListeners();
      return _user != null;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  Future<bool> changePassword(String newPassword) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final currentUser = _authService.currentUser;
      if (currentUser == null) {
        throw Exception('Utilisateur non connecté');
      }

      // Mettre à jour le mot de passe Firebase Auth
      await currentUser.updatePassword(newPassword);

      // Mettre à jour le statut dans Firestore
      await _firestore.collection('users').doc(currentUser.uid).update({
        'mustChangePassword': false,
        'statut': 'actif',
        'passwordChangedAt': Timestamp.now(),
      });

      // Mettre à jour l'utilisateur local
      _user = _user?.copyWith(
        statut: 'actif',
        mustChangePassword: false,
      );
      UserSession().setUser(_user!);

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

  Future<void> signOut() async {
    await _authService.signOut();
    UserSession().clearSession();
    _user = null;
    notifyListeners();
  }
}
