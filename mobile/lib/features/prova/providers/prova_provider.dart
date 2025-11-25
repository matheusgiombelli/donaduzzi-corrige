import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:donaduzzi_corrige/core/network/dio_client.dart';
import 'package:donaduzzi_corrige/features/prova/models/prova_model.dart';
import 'package:donaduzzi_corrige/features/prova/services/prova_service.dart';

/// Provider do ProvaService.
final provaServiceProvider = Provider<ProvaService>((ref) {
  final dio = ref.watch(dioClientProvider);
  return ProvaService(dio);
});

/// Provider que lista todas as provas.
final provasProvider = FutureProvider<List<Prova>>((ref) async {
  final service = ref.watch(provaServiceProvider);
  return await service.getProvas();
});

/// Provider que busca uma prova por ID.
final provaPorIdProvider = FutureProvider.family<Prova, int>((ref, id) async {
  final service = ref.watch(provaServiceProvider);
  return await service.getProvaPorId(id);
});

/// Provider que lista provas de uma turma específica.
final provasPorTurmaProvider = FutureProvider.family<List<Prova>, int>((ref, turmaId) async {
  final service = ref.watch(provaServiceProvider);
  return await service.getProvas(turmaId: turmaId);
});

/// Provider que busca todas as variações de um grupo de provas.
final variacoesGrupoProvider = FutureProvider.family<List<Prova>, String>((ref, grupoProvaId) async {
  final service = ref.watch(provaServiceProvider);
  return await service.getProvas(grupoProvaId: grupoProvaId);
});

/// Provider para invalidar a lista de provas (força refresh).
void invalidarProvas(WidgetRef ref) {
  ref.invalidate(provasProvider);
}

/// Provider para invalidar uma prova específica (força refresh).
void invalidarProva(WidgetRef ref, int id) {
  ref.invalidate(provaPorIdProvider(id));
}

/// Provider que busca cálculo detalhado de uma prova.
///
/// Retorna valores brutos, total bruto possível e fator de normalização.
final calculoProvaProvider = FutureProvider.family<ProvaCalculo, int>((ref, provaId) async {
  final service = ref.watch(provaServiceProvider);
  return await service.getCalculoProva(provaId);
});

/// Provider para invalidar o cálculo de uma prova (força refresh).
void invalidarCalculoProva(WidgetRef ref, int provaId) {
  ref.invalidate(calculoProvaProvider(provaId));
}
