import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:donaduzzi_corrige/features/questoes/models/turma.dart';
import 'package:donaduzzi_corrige/features/questoes/services/turma_service.dart';

/// Provider family para listar turmas de uma disciplina específica na Home.
///
/// Reutiliza o turmaServiceProvider da feature questoes.
/// Usa FutureProvider.autoDispose.family para parametrizar por disciplinaId.
///
/// Exemplo de uso:
/// ```dart
/// final turmasAsync = ref.watch(turmasByDisciplinaProvider(disciplinaId));
/// ```
final turmasByDisciplinaProvider =
    FutureProvider.autoDispose.family<List<Turma>, int>(
  (ref, disciplinaId) async {
    final service = ref.watch(turmaServiceProvider);
    return await service.getTurmasPorDisciplina(disciplinaId);
  },
);
