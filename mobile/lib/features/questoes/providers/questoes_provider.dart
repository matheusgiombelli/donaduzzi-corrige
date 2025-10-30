import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:donaduzzi_corrige/features/questoes/models/disciplina.dart';
import 'package:donaduzzi_corrige/features/questoes/models/questao.dart';
import 'package:donaduzzi_corrige/features/questoes/services/disciplina_service.dart';
import 'package:donaduzzi_corrige/features/questoes/services/questao_service.dart';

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
