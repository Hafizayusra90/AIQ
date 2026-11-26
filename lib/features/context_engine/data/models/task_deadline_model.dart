import 'package:adapt_iq/features/context_engine/domain/entities/task_deadline.dart';

class TaskDeadlineModel extends TaskDeadline {
  const TaskDeadlineModel({
    required super.id,
    required super.title,
    required super.subject,
    required super.dueDate,
    super.priority,
    super.isCompleted,
  });

  factory TaskDeadlineModel.fromEntity(TaskDeadline entity) {
    return TaskDeadlineModel(
      id: entity.id,
      title: entity.title,
      subject: entity.subject,
      dueDate: entity.dueDate,
      priority: entity.priority,
      isCompleted: entity.isCompleted,
    );
  }

  factory TaskDeadlineModel.fromMap(Map<String, dynamic> map) {
    return TaskDeadlineModel(
      id: map['id'] as String,
      title: map['title'] as String,
      subject: map['subject'] as String,
      dueDate: DateTime.parse(map['dueDate'] as String),
      priority: DeadlinePriority.values.firstWhere(
        (p) => p.name == map['priority'],
        orElse: () => DeadlinePriority.moderate,
      ),
      isCompleted: map['isCompleted'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'subject': subject,
      'dueDate': dueDate.toIso8601String(),
      'priority': priority.name,
      'isCompleted': isCompleted,
    };
  }
}
