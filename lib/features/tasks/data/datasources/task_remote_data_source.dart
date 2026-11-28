import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:whatbytes_task_manager/features/tasks/data/models/task_model.dart';

/// Firestore access. Data lives at `users/{uid}/tasks/{taskId}` so every user
/// only ever touches their own sub-collection (see firestore.rules).
class TaskRemoteDataSource {
  TaskRemoteDataSource(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _tasks(String userId) {
    return _firestore.collection('users').doc(userId).collection('tasks');
  }

  Stream<List<TaskModel>> watchTasks(String userId) {
    return _tasks(userId).snapshots().map(
          (snapshot) => snapshot.docs.map(TaskModel.fromSnapshot).toList(),
        );
  }

  Future<void> addTask(String userId, TaskModel task) {
    return _commit(_tasks(userId).doc().set(task.toMap()));
  }

  Future<void> updateTask(String userId, TaskModel task) {
    return _commit(_tasks(userId).doc(task.id).set(task.toMap()));
  }

  Future<void> deleteTask(String userId, String taskId) {
    return _commit(_tasks(userId).doc(taskId).delete());
  }

  Future<void> setCompleted(String userId, String taskId, bool isCompleted) {
    return _commit(
      _tasks(userId).doc(taskId).update({'isCompleted': isCompleted}),
    );
  }

  /// With offline persistence on, a Firestore write only completes once the
  /// server acknowledges it. When the device is offline the write is already
  /// saved locally (and visible in the UI) and will sync later, so we stop
  /// waiting after a few seconds instead of leaving the UI spinning.
  Future<void> _commit(Future<void> write) {
    return write.timeout(const Duration(seconds: 5), onTimeout: () {});
  }
}
