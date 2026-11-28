import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:whatbytes_task_manager/core/theme/app_theme.dart';
import 'package:whatbytes_task_manager/core/widgets/state_message.dart';
import 'package:whatbytes_task_manager/features/auth/presentation/pages/login_page.dart';
import 'package:whatbytes_task_manager/features/auth/presentation/providers/auth_providers.dart';
import 'package:whatbytes_task_manager/features/tasks/presentation/pages/task_list_page.dart';

class GigTasksApp extends StatelessWidget {
  const GigTasksApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GigTasks',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      home: const AuthGate(),
    );
  }
}

/// Shows the login screen or the task list depending on the auth state.
class AuthGate extends ConsumerWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authStateProvider);
    return auth.when(
      data: (user) => user == null ? const LoginPage() : const TaskListPage(),
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (error, _) => Scaffold(
        body: StateMessage(
          icon: Icons.error_outline_rounded,
          title: 'Something went wrong',
          message: 'We could not check your login status.',
          actionLabel: 'Try again',
          onAction: () => ref.invalidate(authStateProvider),
        ),
      ),
    );
  }
}
