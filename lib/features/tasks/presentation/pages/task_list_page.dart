import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:whatbytes_task_manager/core/errors/failure.dart';
import 'package:whatbytes_task_manager/core/utils/ui_helpers.dart';
import 'package:whatbytes_task_manager/core/widgets/state_message.dart';
import 'package:whatbytes_task_manager/features/auth/presentation/providers/auth_providers.dart';
import 'package:whatbytes_task_manager/features/tasks/domain/entities/task_entity.dart';
import 'package:whatbytes_task_manager/features/tasks/presentation/pages/task_form_page.dart';
import 'package:whatbytes_task_manager/features/tasks/presentation/providers/task_providers.dart';
import 'package:whatbytes_task_manager/features/tasks/presentation/widgets/delete_task_flow.dart';
import 'package:whatbytes_task_manager/features/tasks/presentation/widgets/task_card.dart';
import 'package:whatbytes_task_manager/features/tasks/presentation/widgets/task_filter_bar.dart';
import 'package:whatbytes_task_manager/features/tasks/presentation/widgets/task_summary_card.dart';

class TaskListPage extends ConsumerWidget {
  const TaskListPage({super.key});

  void _openForm(BuildContext context, {TaskEntity? task}) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => TaskFormPage(task: task)),
    );
  }

  Future<void> _toggle(
    BuildContext context,
    WidgetRef ref,
    TaskEntity task,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(taskControllerProvider.notifier).toggleCompleted(task);
    } on Failure catch (failure) {
      showAppMessage(messenger, failure.message, isError: true);
    }
  }

  Future<void> _logout(BuildContext context, WidgetRef ref) async {
    final signOut = ref.read(signOutUserProvider);
    final filterNotifier = ref.read(taskFilterProvider.notifier);
    final messenger = ScaffoldMessenger.of(context);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Log out?'),
        content: const Text('You will need to log in again to see your tasks.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Log out'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    try {
      filterNotifier.reset();
      await signOut();
    } on Failure catch (failure) {
      showAppMessage(messenger, failure.message, isError: true);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final user = ref.watch(currentUserProvider);
    final displayName = user?.displayName?.trim() ?? '';
    final firstName = displayName.isEmpty ? 'there' : displayName.split(' ').first;

    final tasks = ref.watch(filteredTasksProvider);
    final totalCount = switch (ref.watch(tasksStreamProvider)) {
      AsyncData(:final value) => value.length,
      _ => 0,
    };

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'My tasks',
              style: theme.textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            Text(
              'Hi, $firstName 👋',
              style: theme.textTheme.bodySmall
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Log out',
            icon: const Icon(Icons.logout_rounded),
            onPressed: () => _logout(context, ref),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(context),
        icon: const Icon(Icons.add_rounded),
        label: const Text('New task'),
      ),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Column(
              children: [
                const TaskSummaryCard(),
                const TaskFilterBar(),
                Expanded(
                  child: tasks.when(
                    loading: () =>
                        const Center(child: CircularProgressIndicator()),
                    error: (error, _) => StateMessage(
                      icon: Icons.cloud_off_rounded,
                      title: 'Could not load tasks',
                      message: error is Failure
                          ? error.message
                          : 'Something went wrong. Please try again.',
                      actionLabel: 'Retry',
                      onAction: () => ref.invalidate(tasksStreamProvider),
                    ),
                    data: (list) {
                      if (list.isEmpty) {
                        return totalCount == 0
                            ? StateMessage(
                                icon: Icons.checklist_rounded,
                                title: 'No tasks yet',
                                message:
                                    'Add your first task to start planning your gigs.',
                                actionLabel: 'Add a task',
                                onAction: () => _openForm(context),
                              )
                            : StateMessage(
                                icon: Icons.filter_alt_off_rounded,
                                title: 'No matching tasks',
                                message:
                                    'Nothing matches the selected filters.',
                                actionLabel: 'Clear filters',
                                onAction: () =>
                                    ref.read(taskFilterProvider.notifier).reset(),
                              );
                      }
                      return ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                        itemCount: list.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final task = list[index];
                          return TaskCard(
                            key: ValueKey(task.id),
                            task: task,
                            onToggle: () => _toggle(context, ref, task),
                            onTap: () => _openForm(context, task: task),
                            onDelete: () =>
                                confirmAndDeleteTask(context, ref, task),
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
