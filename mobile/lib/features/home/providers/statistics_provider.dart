import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:donaduzzi_corrige/features/home/models/statistics.dart';
import 'package:donaduzzi_corrige/features/home/services/statistics_service.dart';

/// Provider para buscar estatísticas de provas por matéria
/// Usa FutureProvider.autoDispose para liberar recursos quando não estiver em uso
final provasPorMateriaProvider =
    FutureProvider.autoDispose<ProvasPorMateriaStats>((ref) async {
  final statisticsService = ref.watch(statisticsServiceProvider);
  return await statisticsService.getProvasPorMateria();
});

/// Provider para buscar estatísticas gerais do dashboard
/// Usa FutureProvider.autoDispose para liberar recursos quando não estiver em uso
final dashboardStatisticsProvider =
    FutureProvider.autoDispose<DashboardStatistics>((ref) async {
  final statisticsService = ref.watch(statisticsServiceProvider);
  return await statisticsService.getDashboardStatistics();
});
