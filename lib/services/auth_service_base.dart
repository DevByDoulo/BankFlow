abstract class AuthServiceBase {
  Future<Map<String, dynamic>?> signInWithEmail(String email, String password);
  Future<Map<String, dynamic>?> signInWithGoogle();
  Future<void> signOut();
}
