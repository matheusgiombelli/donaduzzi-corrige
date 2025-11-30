import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:donaduzzi_corrige/features/prova/models/prova_model.dart';
import 'package:donaduzzi_corrige/features/prova/providers/prova_provider.dart';

/// Provider family para listar provas de uma turma específica na Home.
///
/// Reutiliza o provaServiceProvider da feature prova.
/// Usa FutureProvider.autoDispose.family para parametrizar por turmaId.
///
/// Exemplo de uso:
/// ```dart
/// final provasAsync = ref.watch(provasByTurmaProvider(turmaId));
/// ```
final provasByTurmaProvider =
    FutureProvider.autoDispose.family<List<Prova>, int>(
  (ref, turmaId) async {
    final service = ref.watch(provaServiceProvider);
    return await service.getProvas(turmaId: turmaId);
  },
);
