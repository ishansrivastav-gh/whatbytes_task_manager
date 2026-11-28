import 'package:whatbytes_task_manager/features/tasks/domain/entities/task_entity.dart';
import 'package:whatbytes_task_manager/features/tasks/domain/repositories/task_repository.dart';

class AddTask {
  const AddTask(this._repository);

  final TaskRepository _repository;

  Future<void> call(String userId, TaskEntity task) =>
      _repository.addTask(userId, task);
}
