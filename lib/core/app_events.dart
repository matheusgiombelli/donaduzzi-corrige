import 'package:flutter/cupertino.dart';

class ProvaPrefill {
  final String disciplina;
  final String turma;
  final DateTime? data;
  const ProvaPrefill({required this.disciplina, required this.turma, this.data});
}

class AppEvents {
  /// tiny hub para eventos simples entre telas (ex.: prefill da aba Provas)
  static final ValueNotifier<ProvaPrefill?> provasPrefill = ValueNotifier<ProvaPrefill?>(null);
}
