import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:donaduzzi_corrige/features/questoes/models/disciplina.dart';
import 'package:donaduzzi_corrige/features/questoes/models/questao.dart';
import 'package:donaduzzi_corrige/features/questoes/models/questao_statistics.dart';
import 'package:donaduzzi_corrige/features/questoes/models/turma.dart';
import 'package:donaduzzi_corrige/features/questoes/services/disciplina_service.dart';
import 'package:donaduzzi_corrige/features/questoes/services/questao_service.dart';
import 'package:donaduzzi_corrige/features/questoes/services/turma_service.dart';

/// Provider para lista de disciplinas do usuário logado.
///
/// Busca as disciplinas do backend via DisciplinaService.
/// Cache em memória durante a sessão (AutoDispose para limpar quando não usado).
final disciplinasProvider = FutureProvider.autoDispose<List<Disciplina>>((ref) async {
  final service = ref.watch(disciplinaServiceProvider);
  return service.getDisciplinas();
});

/// Notifier para gerenciar disciplina selecionada
class SelectedDisciplinaNotifier extends Notifier<Disciplina?> {
  @override
  Disciplina? build() => null;

  /// Define a disciplina selecionada
  void select(Disciplina? disciplina) {
    state = disciplina;
  }

  /// Limpa a seleção
  void clear() {
    state = null;
  }
}

/// Provider para disciplina selecionada.
///
/// Usado para filtrar questões da disciplina específica.
final selectedDisciplinaProvider =
    NotifierProvider<SelectedDisciplinaNotifier, Disciplina?>(() {
  return SelectedDisciplinaNotifier();
});

/// Provider para questões da disciplina selecionada.
///
/// Observa [selectedDisciplinaProvider] e busca questões automaticamente
/// quando uma disciplina é selecionada.
///
/// Refresh inteligente: invalidar este provider atualiza as questões.
final questoesDaDisciplinaProvider =
    FutureProvider.autoDispose<List<Questao>>((ref) async {
  final disciplina = ref.watch(selectedDisciplinaProvider);

  if (disciplina == null) {
    return [];
  }

  final service = ref.watch(questaoServiceProvider);
  return service.getQuestoes(disciplinaId: disciplina.id);
});

/// Provider para buscar todas as questões (sem filtro de disciplina).
///
/// Útil para listagens gerais ou buscas.
final todasQuestoesProvider =
    FutureProvider.autoDispose<List<Questao>>((ref) async {
  final service = ref.watch(questaoServiceProvider);
  return service.getQuestoes();
});

/// Provider para buscar questões por disciplina específica.
///
/// Recebe o ID da disciplina como parâmetro.
final questoesPorDisciplinaProvider =
    FutureProvider.autoDispose.family<List<Questao>, int>((ref, disciplinaId) async {
  final service = ref.watch(questaoServiceProvider);
  return service.getQuestoes(disciplinaId: disciplinaId);
});

/// Provider para buscar todas as turmas do usuário logado.
///
/// Refresh inteligente: invalidar este provider atualiza as turmas.
final turmasProvider =
    FutureProvider.autoDispose<List<Turma>>((ref) async {
  final service = ref.watch(turmaServiceProvider);
  return service.getTurmas();
});

/// Provider para buscar turmas por disciplina específica.
///
/// Recebe o ID da disciplina como parâmetro.
final turmasPorDisciplinaProvider =
    FutureProvider.autoDispose.family<List<Turma>, int>((ref, disciplinaId) async {
  final service = ref.watch(turmaServiceProvider);
  return service.getTurmasPorDisciplina(disciplinaId);
});

/// Provider para buscar estatísticas de questões de uma disciplina.
///
/// Recebe o ID da disciplina como parâmetro.
/// Retorna estatísticas agregadas: por tipo, dificuldade e uso em provas.
final questaoEstatisticasProvider =
    FutureProvider.autoDispose.family<QuestaoEstatisticas, int>((ref, disciplinaId) async {
  final service = ref.watch(questaoServiceProvider);
  return service.getEstatisticasPorDisciplina(disciplinaId);
});
