import 'question.dart';

class ProvaModel {
  String disciplina;
  String turma;
  DateTime data;
  List<Question> questions;

  ProvaModel({
    required this.disciplina,
    required this.turma,
    required this.data,
    this.questions = const [],
  });

  String exportAsText() {
    final buffer = StringBuffer();
    buffer.writeln(
      'Prova: $disciplina - $turma - ${data.toIso8601String().split("T").first}',
    );
    buffer.writeln('-------------------------------');
    for (var i = 0; i < questions.length; i++) {
      final q = questions[i];
      buffer.writeln(
        '${i + 1}. ${q.title} (${q.typeLabel()}, peso: ${q.weightLabel()})',
      );
      buffer.writeln(q.statement);
      if (q.type == QuestionType.mcq) {
        for (var a = 0; a < q.alternatives.length; a++) {
          final marker = (q.correctIndex != null && q.correctIndex == a)
              ? '*'
              : ' ';
          buffer.writeln(
            '  ${String.fromCharCode(65 + a)}$marker) ${q.alternatives[a]}',
          );
        }
      }
      buffer.writeln('');
    }
    return buffer.toString();
  }
}
