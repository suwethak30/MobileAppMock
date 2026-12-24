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

  Deadline copyWith({int? id, bool? completed}) {
    return Deadline(
      title,
      category,
      dueDate,
      id: id ?? this.id,
      applicationDate: applicationDate,
      description: description,
      priority: priority,
      notes: notes,
      completed: completed ?? this.completed,
    );
  }
}
