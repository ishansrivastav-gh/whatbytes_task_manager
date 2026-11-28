import 'package:whatbytes_task_manager/features/tasks/domain/entities/task_entity.dart';
import 'package:whatbytes_task_manager/features/tasks/domain/repositories/task_repository.dart';

class WatchTasks {
  const WatchTasks(this._repository);

  final TaskRepository _repository;

  Stream<List<TaskEntity>> call(String userId) =>
      _repository.watchTasks(userId);
}
