import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:whatbytes_task_manager/core/errors/failure.dart';
import 'package:whatbytes_task_manager/core/utils/ui_helpers.dart';
import 'package:whatbytes_task_manager/features/tasks/domain/entities/task_entity.dart';
import 'package:whatbytes_task_manager/features/tasks/presentation/providers/task_providers.dart';

/// Asks for confirmation, deletes the task and offers an Undo.
/// Returns true when the task was deleted.
Future<bool> confirmAndDeleteTask(
  BuildContext context,
  WidgetRef ref,
  TaskEntity task,
) async {
  // Capture everything that needs `context`/`ref` before the first await.
  final messenger = ScaffoldMessenger.of(context);
  final controller = ref.read(taskControllerProvider.notifier);

  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Delete task?'),
      content: Text('"${task.title}" will be permanently removed.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: const Text('Delete'),
        ),
      ],
    ),
  );
  if (confirmed != true) return false;

  try {
    await controller.deleteTask(task.id);
    showAppMessage(
      messenger,
      'Task deleted',
      actionLabel: 'Undo',
      onAction: () async {
        try {
          await controller.restoreTask(task);
        } on Failure catch (failure) {
          showAppMessage(messenger, failure.message, isError: true);
        }
      },
    );
    return true;
  } on Failure catch (failure) {
    showAppMessage(messenger, failure.message, isError: true);
    return false;
  }
}
