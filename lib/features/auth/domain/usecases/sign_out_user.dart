import 'package:whatbytes_task_manager/features/auth/domain/repositories/auth_repository.dart';

class SignOutUser {
  const SignOutUser(this._repository);

  final AuthRepository _repository;

  Future<void> call() => _repository.signOut();
}
