import 'package:equatable/equatable.dart';
import 'package:whatbytes_task_manager/features/tasks/domain/entities/priority.dart';
import 'package:whatbytes_task_manager/features/tasks/domain/entities/task_entity.dart';

enum StatusFilter {
  all('All'),
  pending('Pending'),
  completed('Completed');

  const StatusFilter(this.label);

  final String label;
}

class TaskFilter extends Equatable {
  const TaskFilter({this.priority, this.status = StatusFilter.all});

  /// null = any priority.
  final Priority? priority;
  final StatusFilter status;

  bool get isActive => priority != null || status != StatusFilter.all;

  TaskFilter withPriority(Priority? value) =>
      TaskFilter(priority: value, status: status);

  TaskFilter withStatus(StatusFilter value) =>
      TaskFilter(priority: priority, status: value);

  bool matches(TaskEntity task) {
    if (priority != null && task.priority != priority) return false;
    switch (status) {
      case StatusFilter.all:
        return true;
      case StatusFilter.pending:
        return !task.isCompleted;
      case StatusFilter.completed:
        return task.isCompleted;
    }
  }

  @override
  List<Object?> get props => [priority, status];
}
