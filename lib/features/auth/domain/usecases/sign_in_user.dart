import 'package:whatbytes_task_manager/features/auth/domain/entities/app_user.dart';
import 'package:whatbytes_task_manager/features/auth/domain/repositories/auth_repository.dart';

class SignInUser {
  const SignInUser(this._repository);

  final AuthRepository _repository;

  Future<AppUser> call({required String email, required String password}) {
    return _repository.signIn(email: email, password: password);
  }
}
