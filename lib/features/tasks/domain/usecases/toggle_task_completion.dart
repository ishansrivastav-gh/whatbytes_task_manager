import 'package:whatbytes_task_manager/features/tasks/domain/repositories/task_repository.dart';

class ToggleTaskCompletion {
  const ToggleTaskCompletion(this._repository);

  final TaskRepository _repository;

  Future<void> call(String userId, String taskId, bool isCompleted) =>
      _repository.setCompleted(userId, taskId, isCompleted);
}
