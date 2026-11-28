import 'package:firebase_auth/firebase_auth.dart';
import 'package:whatbytes_task_manager/core/errors/failure.dart';
import 'package:whatbytes_task_manager/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:whatbytes_task_manager/features/auth/domain/entities/app_user.dart';
import 'package:whatbytes_task_manager/features/auth/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._dataSource);

  final AuthRemoteDataSource _dataSource;

  @override
  Stream<AppUser?> authStateChanges() {
    return _dataSource.userChanges().map(_toAppUser);
  }

  @override
  Future<AppUser> signIn({
    required String email,
    required String password,
  }) {
    return _guard(() async {
      final user = await _dataSource.signIn(email.trim(), password);
      return _toAppUser(user)!;
    });
  }

  @override
  Future<AppUser> register({
    required String name,
    required String email,
    required String password,
  }) {
    return _guard(() async {
      final user = await _dataSource.register(name.trim(), email.trim(), password);
      return _toAppUser(user)!;
    });
  }

  @override
  Future<void> signOut() => _guard(_dataSource.signOut);

  AppUser? _toAppUser(User? user) {
    if (user == null) return null;
    return AppUser(
      uid: user.uid,
      email: user.email ?? '',
      displayName: user.displayName,
    );
  }

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on FirebaseAuthException catch (e) {
      throw Failure(_messageForCode(e.code));
    } catch (_) {
      throw const Failure('Something went wrong. Please try again.');
    }
  }

  static String _messageForCode(String code) {
    switch (code) {
      case 'invalid-email':
        return 'That email address looks invalid.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
      case 'invalid-login-credentials':
        return 'Incorrect email or password. Please try again.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'email-already-in-use':
        return 'An account already exists for this email. Try logging in.';
      case 'weak-password':
        return 'Password is too weak. Use at least 6 characters.';
      case 'operation-not-allowed':
        return 'Email/password sign-in is not enabled in the Firebase console.';
      case 'network-request-failed':
        return 'No internet connection. Check your network and try again.';
      case 'too-many-requests':
        return 'Too many attempts. Please wait a moment and try again.';
      default:
        return 'Authentication failed ($code). Please try again.';
    }
  }
}
