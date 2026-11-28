import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:whatbytes_task_manager/core/errors/failure.dart';
import 'package:whatbytes_task_manager/core/utils/date_formatters.dart';
import 'package:whatbytes_task_manager/core/utils/ui_helpers.dart';
import 'package:whatbytes_task_manager/core/utils/validators.dart';
import 'package:whatbytes_task_manager/core/widgets/app_input.dart';
import 'package:whatbytes_task_manager/core/widgets/primary_button.dart';
import 'package:whatbytes_task_manager/features/tasks/domain/entities/priority.dart';
import 'package:whatbytes_task_manager/features/tasks/domain/entities/task_entity.dart';
import 'package:whatbytes_task_manager/features/tasks/presentation/providers/task_providers.dart';
import 'package:whatbytes_task_manager/features/tasks/presentation/widgets/delete_task_flow.dart';
import 'package:whatbytes_task_manager/features/tasks/presentation/widgets/priority_style.dart';

/// Create a task, or edit one when [task] is provided.
class TaskFormPage extends ConsumerStatefulWidget {
  const TaskFormPage({super.key, this.task});

  final TaskEntity? task;

  @override
  ConsumerState<TaskFormPage> createState() => _TaskFormPageState();
}

class _TaskFormPageState extends ConsumerState<TaskFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late DateTime _dueDate;
  late Priority _priority;
  late bool _completed;
  bool _saving = false;

  bool get _isEditing => widget.task != null;

  @override
  void initState() {
    super.initState();
    final task = widget.task;
    _titleController = TextEditingController(text: task?.title ?? '');
    _descriptionController =
        TextEditingController(text: task?.description ?? '');
    final now = DateTime.now();
    _dueDate = task?.dueDate ?? DateTime(now.year, now.month, now.day + 1, 9);
    _priority = task?.priority ?? Priority.medium;
    _completed = task?.isCompleted ?? false;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickDueDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _dueDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (date == null || !mounted) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_dueDate),
    );
    if (!mounted) return;

    setState(() {
      _dueDate = DateTime(
        date.year,
        date.month,
        date.day,
        time?.hour ?? _dueDate.hour,
        time?.minute ?? _dueDate.minute,
      );
    });
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();

    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final controller = ref.read(taskControllerProvider.notifier);
    setState(() => _saving = true);

    try {
      final existing = widget.task;
      if (existing != null) {
        await controller.updateTask(
          existing.copyWith(
            title: _titleController.text.trim(),
            description: _descriptionController.text.trim(),
            dueDate: _dueDate,
            priority: _priority,
            isCompleted: _completed,
          ),
        );
      } else {
        await controller.addTask(
          title: _titleController.text,
          description: _descriptionController.text,
          dueDate: _dueDate,
          priority: _priority,
        );
      }
      navigator.pop();
      showAppMessage(
        messenger,
        _isEditing ? 'Task updated' : 'Task created',
      );
    } on Failure catch (failure) {
      if (!mounted) return;
      setState(() => _saving = false);
      showAppMessage(messenger, failure.message, isError: true);
    }
  }

  Future<void> _delete() async {
    final task = widget.task;
    if (task == null) return;
    final navigator = Navigator.of(context);
    final deleted = await confirmAndDeleteTask(context, ref, task);
    if (deleted && mounted) navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit task' : 'New task'),
        actions: [
          if (_isEditing)
            IconButton(
              tooltip: 'Delete task',
              icon: const Icon(Icons.delete_outline_rounded),
              onPressed: _saving ? null : _delete,
            ),
        ],
      ),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextFormField(
                      controller: _titleController,
                      textCapitalization: TextCapitalization.sentences,
                      textInputAction: TextInputAction.next,
                      maxLength: 100,
                      validator: Validators.taskTitle,
                      decoration: appInputDecoration(
                        context,
                        label: 'Title',
                        icon: Icons.title_rounded,
                      ).copyWith(counterText: ''),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _descriptionController,
                      textCapitalization: TextCapitalization.sentences,
                      minLines: 3,
                      maxLines: 6,
                      maxLength: 500,
                      validator: Validators.taskDescription,
                      decoration: appInputDecoration(
                        context,
                        label: 'Description (optional)',
                        icon: Icons.notes_rounded,
                      ).copyWith(alignLabelWithHint: true),
                    ),
                    const SizedBox(height: 16),
                    InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: _pickDueDate,
                      child: InputDecorator(
                        decoration: appInputDecoration(
                          context,
                          label: 'Due date & time',
                          icon: Icons.event_outlined,
                          suffix: const Icon(Icons.edit_calendar_outlined),
                        ),
                        child: Text(
                          AppDateFormat.due(_dueDate),
                          style: theme.textTheme.bodyLarge,
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Priority',
                      style: theme.textTheme.titleSmall
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 8),
                    SegmentedButton<Priority>(
                      showSelectedIcon: false,
                      segments: [
                        for (final priority in Priority.values)
                          ButtonSegment<Priority>(
                            value: priority,
                            icon: Icon(
                              Icons.flag_rounded,
                              size: 18,
                              color: priority.color,
                            ),
                            label: Text(priority.label),
                          ),
                      ],
                      selected: {_priority},
                      onSelectionChanged: (selection) =>
                          setState(() => _priority = selection.first),
                    ),
                    if (_isEditing) ...[
                      const SizedBox(height: 16),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Mark as completed'),
                        value: _completed,
                        onChanged: (value) =>
                            setState(() => _completed = value),
                      ),
                    ],
                    const SizedBox(height: 28),
                    PrimaryButton(
                      label: _isEditing ? 'Save changes' : 'Create task',
                      icon: Icons.check_rounded,
                      isLoading: _saving,
                      onPressed: _save,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
