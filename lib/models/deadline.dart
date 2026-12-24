enum DeadlineStatus { upcoming, dueSoon, overdue, completed }

extension DeadlineStatusLabel on DeadlineStatus {
  String get label {
    switch (this) {
      case DeadlineStatus.upcoming:
        return 'Upcoming';
      case DeadlineStatus.dueSoon:
        return 'Due Soon';
      case DeadlineStatus.overdue:
        return 'Overdue';
      case DeadlineStatus.completed:
        return 'Completed';
    }
  }
}

class Deadline {
  Deadline(
    this.title,
    this.category,
    this.dueDate, {
    this.id,
    this.applicationDate,
    this.description,
    this.priority = 'Medium',
    this.notes,
    this.completed = false,
  });

  final int? id;
  final String title;
  final String category;
  final DateTime dueDate;
  final DateTime? applicationDate;
  final String? description;
  final String priority;
  final String? notes;
  bool completed;

  DeadlineStatus statusAt(DateTime now) {
    if (completed) return DeadlineStatus.completed;

    final today = DateTime(now.year, now.month, now.day);
    final due = DateTime(dueDate.year, dueDate.month, dueDate.day);
    if (due.isBefore(today)) return DeadlineStatus.overdue;
    if (due.difference(today).inDays <= 7) return DeadlineStatus.dueSoon;
    return DeadlineStatus.upcoming;
  }

  Deadline copyWith({
    int? id,
    String? title,
    String? category,
    DateTime? dueDate,
    DateTime? applicationDate,
    String? description,
    String? priority,
    String? notes,
    bool? completed,
  }) {
    return Deadline(
      title ?? this.title,
      category ?? this.category,
      dueDate ?? this.dueDate,
      id: id ?? this.id,
      applicationDate: applicationDate ?? this.applicationDate,
      description: description ?? this.description,
      priority: priority ?? this.priority,
      notes: notes ?? this.notes,
      completed: completed ?? this.completed,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'category': category,
    'dueDate': dueDate.toIso8601String(),
    'applicationDate': applicationDate?.toIso8601String(),
    'description': description,
    'priority': priority,
    'notes': notes,
    'completed': completed,
  };
}
