class SafetyGuideline {
  final String id;
  final String title;
  final String category;
  final List<String> steps;

  const SafetyGuideline({
    required this.id,
    required this.title,
    required this.category,
    required this.steps,
  });

  factory SafetyGuideline.fromJson(Map<String, dynamic> json) => SafetyGuideline(
        id: json['id']?.toString() ?? '',
        title: json['title']?.toString() ?? '',
        category: json['category']?.toString() ?? '',
        steps: (json['steps'] as List?)?.map((e) => e.toString()).toList() ?? const [],
      );
}

class ResponseProtocol {
  final String phase; // Before, During, After
  final String summary;
  final List<String> actions;

  const ResponseProtocol({
    required this.phase,
    required this.summary,
    required this.actions,
  });

  factory ResponseProtocol.fromJson(Map<String, dynamic> json) => ResponseProtocol(
        phase: json['phase']?.toString() ?? '',
        summary: json['summary']?.toString() ?? '',
        actions: (json['actions'] as List?)?.map((e) => e.toString()).toList() ?? const [],
      );
}
