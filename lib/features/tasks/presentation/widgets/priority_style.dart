import 'package:flutter/material.dart';
import 'package:whatbytes_task_manager/features/tasks/domain/entities/priority.dart';

extension PriorityStyle on Priority {
  Color get color {
    switch (this) {
      case Priority.low:
        return const Color(0xFF2E9E5B);
      case Priority.medium:
        return const Color(0xFFE59A0B);
      case Priority.high:
        return const Color(0xFFD93B3B);
    }
  }
}
