enum QuestionType { mcq, discursive }

enum Weight { low, medium, high }

class Question {
  String title;
  String statement;
  QuestionType type;
  List<String> alternatives;
  int? correctIndex; // só para MCQ
  Weight weight;

  Question({
    required this.title,
    required this.statement,
    required this.type,
    this.alternatives = const [],
    this.correctIndex,
    this.weight = Weight.medium,
  });

  String weightLabel() {
    switch (weight) {
      case Weight.low:
        return 'Baixo';
      case Weight.medium:
        return 'Médio';
      case Weight.high:
        return 'Alto';
    }
  }

  String typeLabel() =>
      type == QuestionType.mcq ? 'Múltipla Escolha' : 'Dissertativa';
}
