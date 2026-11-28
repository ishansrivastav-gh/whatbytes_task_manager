import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:whatbytes_task_manager/core/providers/firebase_providers.dart';
import 'package:whatbytes_task_manager/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:whatbytes_task_manager/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:whatbytes_task_manager/features/auth/domain/entities/app_user.dart';
import 'package:whatbytes_task_manager/features/auth/domain/repositories/auth_repository.dart';
import 'package:whatbytes_task_manager/features/auth/domain/usecases/register_user.dart';
import 'package:whatbytes_task_manager/features/auth/domain/usecases/sign_in_user.dart';
import 'package:whatbytes_task_manager/features/auth/domain/usecases/sign_out_user.dart';
import 'package:whatbytes_task_manager/features/auth/domain/usecases/watch_auth_state.dart';

final authRemoteDataSourceProvider = Provider<AuthRemoteDataSource>(
  (ref) => AuthRemoteDataSource(ref.watch(firebaseAuthProvider)),
);

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepositoryImpl(ref.watch(authRemoteDataSourceProvider)),
);

final signInUserProvider = Provider<SignInUser>(
  (ref) => SignInUser(ref.watch(authRepositoryProvider)),
);

final registerUserProvider = Provider<RegisterUser>(
  (ref) => RegisterUser(ref.watch(authRepositoryProvider)),
);

final signOutUserProvider = Provider<SignOutUser>(
  (ref) => SignOutUser(ref.watch(authRepositoryProvider)),
);

final watchAuthStateProvider = Provider<WatchAuthState>(
  (ref) => WatchAuthState(ref.watch(authRepositoryProvider)),
);

/// Stream of the signed-in user (null = signed out).
final authStateProvider = StreamProvider<AppUser?>(
  (ref) => ref.watch(watchAuthStateProvider)(),
);

/// The current user, or null while loading / signed out.
final currentUserProvider = Provider<AppUser?>((ref) {
  final state = ref.watch(authStateProvider);
  return switch (state) {
    AsyncData(:final value) => value,
    _ => null,
  };
});
