import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:whatbytes_task_manager/core/errors/failure.dart';
import 'package:whatbytes_task_manager/core/providers/firebase_providers.dart';
import 'package:whatbytes_task_manager/features/auth/presentation/providers/auth_providers.dart';
import 'package:whatbytes_task_manager/features/tasks/data/datasources/task_remote_data_source.dart';
import 'package:whatbytes_task_manager/features/tasks/data/repositories/task_repository_impl.dart';
import 'package:whatbytes_task_manager/features/tasks/domain/entities/priority.dart';
import 'package:whatbytes_task_manager/features/tasks/domain/entities/task_entity.dart';
import 'package:whatbytes_task_manager/features/tasks/domain/entities/task_filter.dart';
import 'package:whatbytes_task_manager/features/tasks/domain/repositories/task_repository.dart';
import 'package:whatbytes_task_manager/features/tasks/domain/usecases/add_task.dart';
import 'package:whatbytes_task_manager/features/tasks/domain/usecases/delete_task.dart';
import 'package:whatbytes_task_manager/features/tasks/domain/usecases/filter_and_sort_tasks.dart';
import 'package:whatbytes_task_manager/features/tasks/domain/usecases/toggle_task_completion.dart';
import 'package:whatbytes_task_manager/features/tasks/domain/usecases/update_task.dart';
import 'package:whatbytes_task_manager/features/tasks/domain/usecases/watch_tasks.dart';

// ---------------------------------------------------------------------------
// Dependency wiring (data -> domain)
// ---------------------------------------------------------------------------

final taskRemoteDataSourceProvider = Provider<TaskRemoteDataSource>(
  (ref) => TaskRemoteDataSource(ref.watch(firestoreProvider)),
);

final taskRepositoryProvider = Provider<TaskRepository>(
  (ref) => TaskRepositoryImpl(ref.watch(taskRemoteDataSourceProvider)),
);

final watchTasksUseCaseProvider = Provider<WatchTasks>(
  (ref) => WatchTasks(ref.watch(taskRepositoryProvider)),
);

final addTaskUseCaseProvider = Provider<AddTask>(
  (ref) => AddTask(ref.watch(taskRepositoryProvider)),
);

final updateTaskUseCaseProvider = Provider<UpdateTask>(
  (ref) => UpdateTask(ref.watch(taskRepositoryProvider)),
);

final deleteTaskUseCaseProvider = Provider<DeleteTask>(
  (ref) => DeleteTask(ref.watch(taskRepositoryProvider)),
);

final toggleTaskUseCaseProvider = Provider<ToggleTaskCompletion>(
  (ref) => ToggleTaskCompletion(ref.watch(taskRepositoryProvider)),
);

final filterAndSortUseCaseProvider = Provider<FilterAndSortTasks>(
  (ref) => const FilterAndSortTasks(),
);

// ---------------------------------------------------------------------------
// State
// ---------------------------------------------------------------------------

/// Live list of ALL the signed-in user's tasks (unfiltered).
final tasksStreamProvider = StreamProvider.autoDispose<List<TaskEntity>>((ref) {
  final uid = ref.watch(currentUserProvider.select((user) => user?.uid));
  if (uid == null) return Stream<List<TaskEntity>>.value(const <TaskEntity>[]);
  return ref.watch(watchTasksUseCaseProvider)(uid);
});

class TaskFilterNotifier extends Notifier<TaskFilter> {
  @override
  TaskFilter build() => const TaskFilter();

  void setPriority(Priority? priority) {
    state = state.withPriority(priority);
  }

  void setStatus(StatusFilter status) {
    state = state.withStatus(status);
  }

  void reset() {
    state = const TaskFilter();
  }
}

final taskFilterProvider =
    NotifierProvider<TaskFilterNotifier, TaskFilter>(TaskFilterNotifier.new);

/// Tasks after applying the active filter, sorted by due date (earliest first).
final filteredTasksProvider =
    Provider.autoDispose<AsyncValue<List<TaskEntity>>>((ref) {
  final tasks = ref.watch(tasksStreamProvider);
  final filter = ref.watch(taskFilterProvider);
  final filterAndSort = ref.watch(filterAndSortUseCaseProvider);
  return tasks.whenData((list) => filterAndSort(list, filter));
});

/// Write operations (create / edit / delete / toggle). Methods throw a
/// [Failure] with a user-friendly message when something goes wrong.
class TaskController extends Notifier<void> {
  @override
  void build() {}

  String _uid() {
    final user = ref.read(currentUserProvider);
    if (user == null) {
      throw const Failure('You are signed out. Please log in again.');
    }
    return user.uid;
  }

  Future<void> addTask({
    required String title,
    required String description,
    required DateTime dueDate,
    required Priority priority,
  }) {
    final task = TaskEntity(
      id: '',
      title: title.trim(),
      description: description.trim(),
      dueDate: dueDate,
      priority: priority,
      isCompleted: false,
      createdAt: DateTime.now(),
    );
    return ref.read(addTaskUseCaseProvider)(_uid(), task);
  }

  Future<void> updateTask(TaskEntity task) {
    return ref.read(updateTaskUseCaseProvider)(_uid(), task);
  }

  Future<void> deleteTask(String taskId) {
    return ref.read(deleteTaskUseCaseProvider)(_uid(), taskId);
  }

  /// Re-creates a task that was just deleted (the "Undo" action).
  Future<void> restoreTask(TaskEntity task) => updateTask(task);

  Future<void> toggleCompleted(TaskEntity task) {
    return ref.read(toggleTaskUseCaseProvider)(
      _uid(),
      task.id,
      !task.isCompleted,
    );
  }
}

final taskControllerProvider =
    NotifierProvider<TaskController, void>(TaskController.new);
