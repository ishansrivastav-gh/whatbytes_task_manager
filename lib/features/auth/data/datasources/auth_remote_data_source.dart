import 'package:firebase_auth/firebase_auth.dart';

/// Thin wrapper around [FirebaseAuth]. Throws raw [FirebaseAuthException]s;
/// the repository translates them into user-friendly failures.
class AuthRemoteDataSource {
  AuthRemoteDataSource(this._auth);

  final FirebaseAuth _auth;

  /// `userChanges` (not `authStateChanges`) so profile updates such as the
  /// display name set right after registration are also emitted.
  Stream<User?> userChanges() => _auth.userChanges();

  Future<User> signIn(String email, String password) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    return credential.user!;
  }

  Future<User> register(String name, String email, String password) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    final user = credential.user!;
    await user.updateDisplayName(name);
    return user;
  }

  Future<void> signOut() => _auth.signOut();
}
