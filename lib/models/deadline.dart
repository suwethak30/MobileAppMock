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
}
