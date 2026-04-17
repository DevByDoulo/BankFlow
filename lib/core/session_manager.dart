import '../models/user_model.dart';

class UserSession {
  static final UserSession _instance = UserSession._internal();

  factory UserSession() => _instance;

  UserSession._internal();

  UserModel? _currentUser;
  bool _isAuthenticated = false;

  UserModel? get currentUser => _currentUser;
  bool get isAuthenticated => _isAuthenticated;
  bool get isAdmin => _currentUser?.role == 'admin';
  bool get isClient => _currentUser?.role == 'client';

  void setUser(UserModel user) {
    _currentUser = user;
    _isAuthenticated = true;
  }

  void clearSession() {
    _currentUser = null;
    _isAuthenticated = false;
  }

  String get userId => _currentUser?.uid ?? '';
  String get userName => _currentUser?.nom ?? '';
  String get userEmail => _currentUser?.email ?? '';
  String get userRole => _currentUser?.role ?? '';

  UserModel? getUser() => _currentUser;
}
