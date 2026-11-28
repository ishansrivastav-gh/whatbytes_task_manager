import 'package:whatbytes_task_manager/features/tasks/domain/entities/task_entity.dart';

abstract class TaskRepository {
  Stream<List<TaskEntity>> watchTasks(String userId);

  /// Creates a task (the `id` of [task] is ignored and generated).
  Future<void> addTask(String userId, TaskEntity task);

  /// Writes [task] at its own id (also used to restore a deleted task).
  Future<void> updateTask(String userId, TaskEntity task);

  Future<void> deleteTask(String userId, String taskId);

  Future<void> setCompleted(String userId, String taskId, bool isCompleted);
}
