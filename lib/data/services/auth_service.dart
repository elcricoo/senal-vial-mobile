import 'package:firebase_auth/firebase_auth.dart';
import '../../shared/utils/error_mapper.dart';

/// Servicio de autenticación con Firebase Authentication (RF-28).
class AuthService {
  AuthService({FirebaseAuth? auth}) : _auth = auth ?? FirebaseAuth.instance;

  final FirebaseAuth _auth;

  User? get currentUser => _auth.currentUser;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  User requireCurrentUser() {
    final user = _auth.currentUser;
    if (user == null) {
      throw Exception('Tu sesión ha expirado. Inicia sesión nuevamente.');
    }
    return user;
  }

  Future<UserCredential> signIn({
    required String email,
    required String password,
  }) async {
    try {
      return await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      throw Exception(ErrorMapper.fromAuth(e));
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }
}
