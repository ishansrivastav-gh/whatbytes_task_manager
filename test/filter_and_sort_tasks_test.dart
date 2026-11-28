import 'package:flutter_test/flutter_test.dart';
import 'package:whatbytes_task_manager/features/tasks/domain/entities/priority.dart';
import 'package:whatbytes_task_manager/features/tasks/domain/entities/task_entity.dart';
import 'package:whatbytes_task_manager/features/tasks/domain/entities/task_filter.dart';
import 'package:whatbytes_task_manager/features/tasks/domain/usecases/filter_and_sort_tasks.dart';

TaskEntity _task(
  String id,
  DateTime due, {
  Priority priority = Priority.medium,
  bool done = false,
}) {
  return TaskEntity(
    id: id,
    title: 'Task $id',
    description: '',
    dueDate: due,
    priority: priority,
    isCompleted: done,
    createdAt: DateTime(2026, 1, 1),
  );
}

void main() {
  const useCase = FilterAndSortTasks();

  final tasks = [
    _task('c', DateTime(2026, 12, 3), priority: Priority.low, done: true),
    _task('a', DateTime(2026, 12, 1), priority: Priority.high),
    _task('b', DateTime(2026, 12, 2), priority: Priority.high, done: true),
    _task('d', DateTime(2026, 12, 4)),
  ];

  List<String> ids(List<TaskEntity> list) => list.map((t) => t.id).toList();

  test('sorts by due date, earliest first', () {
    final result = useCase(tasks, const TaskFilter());
    expect(ids(result), ['a', 'b', 'c', 'd']);
  });

  test('filters by priority', () {
    final result =
        useCase(tasks, const TaskFilter(priority: Priority.high));
    expect(ids(result), ['a', 'b']);
  });

  test('filters by status', () {
    final pending =
        useCase(tasks, const TaskFilter(status: StatusFilter.pending));
    final completed =
        useCase(tasks, const TaskFilter(status: StatusFilter.completed));
    expect(ids(pending), ['a', 'd']);
    expect(ids(completed), ['b', 'c']);
  });

  test('combines priority and status filters', () {
    final result = useCase(
      tasks,
      const TaskFilter(
        priority: Priority.high,
        status: StatusFilter.completed,
      ),
    );
    expect(ids(result), ['b']);
  });

  test('does not mutate the input list', () {
    final original = ids(tasks);
    useCase(tasks, const TaskFilter());
    expect(ids(tasks), original);
  });
}
