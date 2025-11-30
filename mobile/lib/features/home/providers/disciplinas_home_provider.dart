import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:donaduzzi_corrige/features/questoes/models/disciplina.dart';
import 'package:donaduzzi_corrige/features/questoes/services/disciplina_service.dart';

/// Provider para listar disciplinas do usuário logado na Home.
///
/// Reutiliza o disciplinaServiceProvider da feature questoes.
/// Usa FutureProvider.autoDispose para liberar recursos quando não estiver em uso.
final disciplinasHomeProvider =
    FutureProvider.autoDispose<List<Disciplina>>((ref) async {
  final service = ref.watch(disciplinaServiceProvider);
  return await service.getDisciplinas();
});
