class DecisionResult {
  final String choice;
  final List<String> reasoning;
  final Map<String, String> alternatives;

  DecisionResult({
    required this.choice,
    required this.reasoning,
    required this.alternatives,
  });

  factory DecisionResult.fromJson(Map<String, dynamic> json) {
    return DecisionResult(
      choice: json['choice'],
      reasoning: List<String>.from(json['reasoning']),
      alternatives: Map<String, String>.from(json['alternatives']),
    );
  }
}

