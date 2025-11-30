import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:donaduzzi_corrige/features/home/models/statistics.dart';
import 'package:donaduzzi_corrige/features/home/services/statistics_service.dart';

/// Provider para buscar estatísticas de provas por matéria/disciplina.
///
/// Usa FutureProvider.autoDispose para liberar recursos quando não estiver em uso.
/// Consome o endpoint /api/statistics/provas-por-disciplina do backend.
final provasPorMateriaProvider =
    FutureProvider.autoDispose<ProvasPorMateriaStats>((ref) async {
  final statisticsService = ref.watch(statisticsServiceProvider);
  return await statisticsService.getProvasPorMateria();
});
