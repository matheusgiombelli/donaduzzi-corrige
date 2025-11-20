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

/// Provider para invalidar a lista de provas (força refresh).
void invalidarProvas(WidgetRef ref) {
  ref.invalidate(provasProvider);
}

/// Provider para invalidar uma prova específica (força refresh).
void invalidarProva(WidgetRef ref, int id) {
  ref.invalidate(provaPorIdProvider(id));
}
