import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:whatbytes_task_manager/features/tasks/presentation/providers/task_providers.dart';

/// Progress overview ("3 of 8 tasks completed") above the list.
class TaskSummaryCard extends ConsumerWidget {
  const TaskSummaryCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tasks = ref.watch(tasksStreamProvider);
    return switch (tasks) {
      AsyncData(:final value) when value.isNotEmpty => _buildCard(
          context,
          total: value.length,
          done: value.where((t) => t.isCompleted).length,
          overdue: value.where((t) => t.isOverdue).length,
        ),
      _ => const SizedBox.shrink(),
    };
  }

  Widget _buildCard(
    BuildContext context, {
    required int total,
    required int done,
    required int overdue,
  }) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '$done of $total tasks completed',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: scheme.onPrimaryContainer,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (overdue > 0)
                Text(
                  '$overdue overdue',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: scheme.error,
                    fontWeight: FontWeight.w700,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: total == 0 ? 0 : done / total,
              minHeight: 8,
              backgroundColor: scheme.onPrimaryContainer.withAlpha(30),
            ),
          ),
        ],
      ),
    );
  }
}
