import 'package:equatable/equatable.dart';

enum DeadlinePriority {
  urgent(label: 'Urgent (<24h)', level: 3),
  moderate(label: 'Moderate (<3d)', level: 2),
  planned(label: 'Planned (>3d)', level: 1);

  final String label;
  final int level;
  const DeadlinePriority({required this.label, required this.level});
}

/// Represents an upcoming assignment, exam, or project milestone.
class TaskDeadline extends Equatable {
  final String id;
  final String title;
  final String subject;
  final DateTime dueDate;
  final DeadlinePriority priority;
  final bool isCompleted;

  const TaskDeadline({
    required this.id,
    required this.title,
    required this.subject,
    required this.dueDate,
    this.priority = DeadlinePriority.moderate,
    this.isCompleted = false,
  });

  bool get isDueWithin24Hours {
    final diff = dueDate.difference(DateTime.now());
    return !diff.isNegative && diff.inHours <= 24;
  }

  bool get isOverdue {
    return dueDate.isBefore(DateTime.now());
  }

  TaskDeadline copyWith({
    String? id,
    String? title,
    String? subject,
    DateTime? dueDate,
    DeadlinePriority? priority,
    bool? isCompleted,
  }) {
    return TaskDeadline(
      id: id ?? this.id,
      title: title ?? this.title,
      subject: subject ?? this.subject,
      dueDate: dueDate ?? this.dueDate,
      priority: priority ?? this.priority,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }

  @override
  List<Object?> get props => [id, title, subject, dueDate, priority, isCompleted];
}
