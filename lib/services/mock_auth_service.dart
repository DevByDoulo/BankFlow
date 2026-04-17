import 'auth_service_base.dart';

class MockAuthService implements AuthServiceBase {
  String? _currentUserId;
  String? _currentUserRole;

  bool get isLoggedIn => _currentUserId != null;

  @override
  Future<Map<String, dynamic>?> signInWithEmail(
      String email, String password) async {
    await Future.delayed(const Duration(seconds: 1));

    if (email.isEmpty || password.isEmpty) {
      throw Exception('Email et mot de passe requis');
    }

    if (!email.contains('@')) {
      throw Exception('Email invalide');
    }

    if (password.length < 6) {
      throw Exception('Mot de passe incorrect');
    }

    _currentUserId = 'user_123';
    _currentUserRole = email.contains('admin') ? 'admin' : 'client';

    return {
      'uid': _currentUserId,
      'nom': 'Test User',
      'email': email,
      'telephone': '',
      'role': _currentUserRole,
      'statut': 'actif',
      'createdAt': DateTime.now(),
    };
  }

  @override
  Future<Map<String, dynamic>?> signInWithGoogle() async {
    await Future.delayed(const Duration(seconds: 1));

    _currentUserId = 'google_user_456';
    _currentUserRole = 'client';

    return {
      'uid': _currentUserId,
      'nom': 'Google User',
      'email': 'user@gmail.com',
      'telephone': '',
      'role': _currentUserRole,
      'statut': 'actif',
      'createdAt': DateTime.now(),
    };
  }

  @override
  Future<void> signOut() async {
    await Future.delayed(const Duration(milliseconds: 500));
    _currentUserId = null;
    _currentUserRole = null;
  }
}
