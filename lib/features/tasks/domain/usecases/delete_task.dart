import 'package:whatbytes_task_manager/features/tasks/domain/repositories/task_repository.dart';

class DeleteTask {
  const DeleteTask(this._repository);

  final TaskRepository _repository;

  Future<void> call(String userId, String taskId) =>
      _repository.deleteTask(userId, taskId);
}
