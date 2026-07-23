enum Priority { low, medium, high }

abstract class Task {
  final String id;
  String title;
  Priority priority;
  DateTime? deadline;
  bool isDone;

  Task({
    required this.id,
    required this.title,
    required this.priority,
    this.deadline,
    this.isDone = false,
  });

  Map<String, dynamic> toJson();

  @override
  String toString() {
    final status = isDone ? '[✓]' : '[ ]';
    final dateStr = deadline != null ? ' (Deadline: ${deadline!.toIso8601String().split('T')[0]})' : '';
    return '$status $id: $title | Priority: ${priority.name.toUpperCase()}$dateStr';
  }
}

class StandardTask extends Task {
  StandardTask({
    required super.id,
    required super.title,
    required super.priority,
    super.deadline,
    super.isDone,
  });

  factory StandardTask.fromJson(Map<String, dynamic> json) {
    return StandardTask(
      id: json['id'] as String,
      title: json['title'] as String,
      priority: Priority.values.byName(json['priority'] as String),
      deadline: json['deadline'] != null ? DateTime.parse(json['deadline'] as String) : null,
      isDone: json['isDone'] as bool? ?? false,
    );
  }

  @override
  Map<String, dynamic> toJson() => {
        'type': 'standard',
        'id': id,
        'title': title,
        'priority': priority.name,
        'deadline': deadline?.toIso8601String(),
        'isDone': isDone,
      };
}

class UrgentTask extends Task {
  final String urgencyReason;

  UrgentTask({
    required super.id,
    required super.title,
    super.priority = Priority.high,
    super.deadline,
    super.isDone,
    required this.urgencyReason,
  });

  factory UrgentTask.fromJson(Map<String, dynamic> json) {
    return UrgentTask(
      id: json['id'] as String,
      title: json['title'] as String,
      priority: Priority.values.byName(json['priority'] as String),
      deadline: json['deadline'] != null ? DateTime.parse(json['deadline'] as String) : null,
      isDone: json['isDone'] as bool? ?? false,
      urgencyReason: json['urgencyReason'] as String? ?? 'High Priority',
    );
  }

  @override
  Map<String, dynamic> toJson() => {
        'type': 'urgent',
        'id': id,
        'title': title,
        'priority': priority.name,
        'deadline': deadline?.toIso8601String(),
        'isDone': isDone,
        'urgencyReason': urgencyReason,
      };

  @override
  String toString() => '${super.toString()} [URGENT: $urgencyReason]';
}