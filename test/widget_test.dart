import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:whatbytes_task_manager/features/tasks/domain/entities/priority.dart';
import 'package:whatbytes_task_manager/features/tasks/domain/entities/task_entity.dart';
import 'package:whatbytes_task_manager/features/tasks/presentation/widgets/task_card.dart';

void main() {
  testWidgets('TaskCard shows task details and reports toggles',
      (tester) async {
    var toggled = false;
    final task = TaskEntity(
      id: '1',
      title: 'Buy charging cables',
      description: 'For the delivery bikes',
      dueDate: DateTime(2099, 1, 1, 10),
      priority: Priority.high,
      isCompleted: false,
      createdAt: DateTime(2026, 1, 1),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TaskCard(
            task: task,
            onToggle: () => toggled = true,
            onTap: () {},
            onDelete: () {},
          ),
        ),
      ),
    );

    expect(find.text('Buy charging cables'), findsOneWidget);
    expect(find.text('For the delivery bikes'), findsOneWidget);
    expect(find.text('High'), findsOneWidget);

    await tester.tap(find.byType(Checkbox));
    expect(toggled, isTrue);
  });
}
