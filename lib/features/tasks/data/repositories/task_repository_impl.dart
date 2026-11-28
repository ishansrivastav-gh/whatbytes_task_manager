import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:whatbytes_task_manager/core/errors/failure.dart';
import 'package:whatbytes_task_manager/features/tasks/data/datasources/task_remote_data_source.dart';
import 'package:whatbytes_task_manager/features/tasks/data/models/task_model.dart';
import 'package:whatbytes_task_manager/features/tasks/domain/entities/task_entity.dart';
import 'package:whatbytes_task_manager/features/tasks/domain/repositories/task_repository.dart';

class TaskRepositoryImpl implements TaskRepository {
  TaskRepositoryImpl(this._dataSource);

  final TaskRemoteDataSource _dataSource;

  @override
  Stream<List<TaskEntity>> watchTasks(String userId) {
    return _dataSource.watchTasks(userId).transform(
          StreamTransformer<List<TaskModel>, List<TaskEntity>>.fromHandlers(
            handleData: (data, sink) => sink.add(data),
            handleError: (error, stackTrace, sink) {
              final failure = error is FirebaseException
                  ? Failure(_messageFor(error))
                  : const Failure('Could not load your tasks.');
              sink.addError(failure, stackTrace);
            },
          ),
        );
  }

  @override
  Future<void> addTask(String userId, TaskEntity task) {
    return _guard(
      () => _dataSource.addTask(userId, TaskModel.fromEntity(task)),
    );
  }

  @override
  Future<void> updateTask(String userId, TaskEntity task) {
    return _guard(
      () => _dataSource.updateTask(userId, TaskModel.fromEntity(task)),
    );
  }

  @override
  Future<void> deleteTask(String userId, String taskId) {
    return _guard(() => _dataSource.deleteTask(userId, taskId));
  }

  @override
  Future<void> setCompleted(String userId, String taskId, bool isCompleted) {
    return _guard(
      () => _dataSource.setCompleted(userId, taskId, isCompleted),
    );
  }

  Future<void> _guard(Future<void> Function() action) async {
    try {
      await action();
    } on FirebaseException catch (e) {
      throw Failure(_messageFor(e));
    } catch (_) {
      throw const Failure('Something went wrong. Please try again.');
    }
  }

  static String _messageFor(FirebaseException e) {
    switch (e.code) {
      case 'permission-denied':
        return "You don't have permission to access these tasks. "
            'Check the Firestore security rules.';
      case 'unavailable':
        return 'You appear to be offline. Changes will sync when you reconnect.';
      case 'not-found':
        return 'That task no longer exists.';
      default:
        return 'Something went wrong (${e.code}). Please try again.';
    }
  }
}
