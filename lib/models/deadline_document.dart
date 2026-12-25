class DeadlineDocument {
  DeadlineDocument({
    this.id,
    required this.deadlineId,
    required this.name,
    this.submitted = false,
  });

  final int? id;
  final int deadlineId;
  String name;
  bool submitted;

  DeadlineDocument copyWith({int? id, String? name, bool? submitted}) {
    return DeadlineDocument(
      id: id ?? this.id,
      deadlineId: deadlineId,
      name: name ?? this.name,
      submitted: submitted ?? this.submitted,
    );
  }
}

double deadlineDocumentProgress(List<DeadlineDocument> documents) {
  if (documents.isEmpty) return 0;
  final submitted = documents.where((document) => document.submitted).length;
  return submitted / documents.length;
}
