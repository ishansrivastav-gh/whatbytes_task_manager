import 'package:whatbytes_task_manager/features/tasks/domain/entities/task_entity.dart';
import 'package:whatbytes_task_manager/features/tasks/domain/entities/task_filter.dart';

/// Applies the priority/status [TaskFilter] and sorts by due date
/// (earliest first). Pure function, so it is trivial to unit test.
class FilterAndSortTasks {
  const FilterAndSortTasks();

  List<TaskEntity> call(List<TaskEntity> tasks, TaskFilter filter) {
    final result = tasks.where(filter.matches).toList();
    result.sort((a, b) {
      final byDue = a.dueDate.compareTo(b.dueDate);
      if (byDue != 0) return byDue;
      return a.createdAt.compareTo(b.createdAt);
    });
    return result;
  }
}
