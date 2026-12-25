class GovernmentService {
  const GovernmentService({
    required this.name,
    required this.category,
    required this.eligibility,
    required this.documents,
    required this.steps,
    required this.website,
  });

  final String name;
  final String category;
  final String eligibility;
  final List<String> documents;
  final List<String> steps;
  final Uri website;
}
