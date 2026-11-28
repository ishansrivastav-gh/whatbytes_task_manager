import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:whatbytes_task_manager/features/tasks/domain/entities/priority.dart';
import 'package:whatbytes_task_manager/features/tasks/domain/entities/task_filter.dart';
import 'package:whatbytes_task_manager/features/tasks/presentation/providers/task_providers.dart';
import 'package:whatbytes_task_manager/features/tasks/presentation/widgets/priority_style.dart';

/// Status segmented control + priority chips.
class TaskFilterBar extends ConsumerWidget {
  const TaskFilterBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(taskFilterProvider);
    final notifier = ref.read(taskFilterProvider.notifier);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: double.infinity,
            child: SegmentedButton<StatusFilter>(
              showSelectedIcon: false,
              segments: [
                for (final status in StatusFilter.values)
                  ButtonSegment<StatusFilter>(
                    value: status,
                    label: Text(status.label),
                  ),
              ],
              selected: {filter.status},
              onSelectionChanged: (selection) =>
                  notifier.setStatus(selection.first),
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              ChoiceChip(
                label: const Text('Any priority'),
                selected: filter.priority == null,
                onSelected: (_) => notifier.setPriority(null),
              ),
              for (final priority in Priority.values)
                ChoiceChip(
                  avatar: Icon(
                    Icons.flag_rounded,
                    size: 16,
                    color: priority.color,
                  ),
                  label: Text(priority.label),
                  selected: filter.priority == priority,
                  onSelected: (_) => notifier.setPriority(
                    filter.priority == priority ? null : priority,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
