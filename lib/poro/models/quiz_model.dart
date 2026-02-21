class Question {
  final String text;
  final List<Answer> answers;

  Question({required this.text, required this.answers});
}

class Answer {
  final String text;
  final Map<String, int> scores; // e.g., {'Top': 1, 'Aggressive': 2}

  Answer({required this.text, required this.scores});
}

class Champion {
  final String name;
  final String role; // Top, Jungle, Mid, Bot, Support
  final String description;
  final String imageUrl; // Placeholder for now
  final Map<String, int> attributes; // e.g., {'Aggressive': 5, 'Range': 2}

  Champion({
    required this.name,
    required this.role,
    required this.description,
    required this.imageUrl,
    required this.attributes,
  });
}
