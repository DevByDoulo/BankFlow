import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

String _getErrorMessage(dynamic e) {
  if (e is FirebaseAuthException) {
    switch (e.code) {
      case 'user-not-found':
        return 'Aucun utilisateur trouvé avec cet email';
      case 'wrong-password':
        return 'Mot de passe incorrect';
      case 'invalid-email':
        return 'Email invalide';
      case 'user-disabled':
        return 'Ce compte a été désactivé';
      case 'too-many-requests':
        return 'Trop de tentatives. Veuillez réessayer plus tard';
      case 'email-already-in-use':
        return 'Cet email est déjà utilisé par un compte existant';
      case 'weak-password':
        return 'Le mot de passe est trop faible';
      case 'invalid-credential':
      case 'credential-already-in-use':
      case 'invalid-verification-code':
      case 'invalid-verification-id':
        return 'Identifiants incorrects. Veuillez vérifier votre email et mot de passe';
      default:
        return e.message ?? 'Erreur d\'authentification';
    }
  }
  return e.toString().replaceAll('Exception: ', '');
}

class RealAuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  User? get currentUser => _auth.currentUser;

  Future<UserCredential> createUserWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      return credential;
    } catch (e) {
      throw Exception(_getErrorMessage(e));
    }
  }

  Future<void> sendPasswordResetEmail({required String email}) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } catch (e) {
      throw Exception(_getErrorMessage(e));
    }
  }

  Future<Map<String, dynamic>?> signInWithEmail(
      String email, String password) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      if (credential.user == null) return null;

      return _getUserData(credential.user!.uid);
    } catch (e) {
      throw Exception(_getErrorMessage(e));
    }
  }

  Future<Map<String, dynamic>?> signInWithGoogle() async {
    try {
      await _googleSignIn.initialize(
        serverClientId:
            '540756822417-15j7h4hs9ci215cvs7sc17ds531hq4qi.apps.googleusercontent.com',
      );
      final googleUser = await _googleSignIn.attemptLightweightAuthentication();
      if (googleUser == null) return null;

      final googleAuth = googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        idToken: googleAuth.idToken,
      );

      final userCredential = await _auth.signInWithCredential(credential);
      if (userCredential.user == null) return null;

      return _getUserData(userCredential.user!.uid, requireExisting: true);
    } catch (e) {
      throw Exception(_getErrorMessage(e));
    }
  }

  Future<Map<String, dynamic>?> _getUserData(String uid,
      {bool requireExisting = false}) async {
    try {
      final doc = await _firestore.collection('users').doc(uid).get();

      if (doc.exists) {
        final data = doc.data()!;
        return {
          'uid': uid,
          'nom': data['nom'] ?? '',
          'email': data['email'] ?? '',
          'telephone': data['telephone'] ?? '',
          'role': data['role'] ?? 'client',
          'statut': data['statut'] ?? 'actif',
          'mustChangePassword': data['mustChangePassword'] ?? false,
          'createdAt': data['createdAt']?.toDate() ?? DateTime.now(),
        };
      }

      if (requireExisting) {
        throw Exception(
            'Compte non trouvé. Veuillez contacter l\'administrateur pour créer votre compte.');
      }

      return _defaultUserData(uid);
    } catch (e) {
      if (requireExisting) {
        throw Exception(
            'Compte non trouvé. Veuillez contacter l\'administrateur pour créer votre compte.');
      }
      return _defaultUserData(uid);
    }
  }

  Map<String, dynamic> _defaultUserData(String uid) {
    return {
      'uid': uid,
      'nom': '',
      'email': '',
      'telephone': '',
      'role': 'client',
      'statut': 'actif',
      'mustChangePassword': false,
      'createdAt': DateTime.now(),
    };
  }

  Future<void> signOut() async {
    await _auth.signOut();
    await _googleSignIn.signOut();
  }
}
