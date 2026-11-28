import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:whatbytes_task_manager/features/tasks/domain/entities/priority.dart';
import 'package:whatbytes_task_manager/features/tasks/domain/entities/task_entity.dart';

/// Firestore representation of a task.
class TaskModel extends TaskEntity {
  const TaskModel({
    required super.id,
    required super.title,
    required super.description,
    required super.dueDate,
    required super.priority,
    required super.isCompleted,
    required super.createdAt,
  });

  factory TaskModel.fromEntity(TaskEntity entity) {
    return TaskModel(
      id: entity.id,
      title: entity.title,
      description: entity.description,
      dueDate: entity.dueDate,
      priority: entity.priority,
      isCompleted: entity.isCompleted,
      createdAt: entity.createdAt,
    );
  }

  factory TaskModel.fromSnapshot(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? const <String, dynamic>{};
    return TaskModel(
      id: doc.id,
      title: (data['title'] as String?) ?? '',
      description: (data['description'] as String?) ?? '',
      dueDate: _toDate(data['dueDate']) ?? DateTime.now(),
      priority: Priority.fromName(data['priority'] as String?),
      isCompleted: (data['isCompleted'] as bool?) ?? false,
      createdAt: _toDate(data['createdAt']) ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'dueDate': Timestamp.fromDate(dueDate),
      'priority': priority.name,
      'isCompleted': isCompleted,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  static DateTime? _toDate(Object? value) {
    return value is Timestamp ? value.toDate() : null;
  }
}
