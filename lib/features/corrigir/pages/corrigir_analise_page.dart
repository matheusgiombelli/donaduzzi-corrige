// lib/features/corrigir/pages/corrigir_analise_page.dart
import 'package:flutter/cupertino.dart';
import '../../../core/app_colors.dart';
import '../../home/pages/corrigir_resumo_page.dart';

class CorrigirAnalisePage extends StatelessWidget {
  final String provaId;
  final String disciplina;
  final List<String> detectedAnswers;

  const CorrigirAnalisePage({
    super.key,
    required this.provaId,
    required this.disciplina,
    required this.detectedAnswers,
  });

  List<String> _mockGabarito(int n) {
    final options = ['A', 'B', 'C', 'D', 'E'];
    return List.generate(n, (i) => options[i % options.length]);
  }

  @override
  Widget build(BuildContext context) {
    final primary = AppColors.primary;
    final gabarito = _mockGabarito(detectedAnswers.length);
    int corrects = 0;
    for (var i = 0; i < detectedAnswers.length; i++) {
      if (detectedAnswers[i].toUpperCase() == gabarito[i]) corrects++;
    }
    final percent = detectedAnswers.isEmpty ? 0 : (corrects / detectedAnswers.length * 100).round();

    Widget statTile(String title, String value) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(color: primary.withOpacity(.08), borderRadius: BorderRadius.circular(12)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: const TextStyle(fontSize: 12, color: CupertinoColors.systemGrey)),
          const SizedBox(height: 6),
          Text(value, style: TextStyle(color: primary, fontWeight: FontWeight.w700)),
        ]),
      );
    }

    Widget numberCircle(int value, {required Color bg}) {
      return Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
        alignment: Alignment.center,
        child: Text('$value', style: const TextStyle(color: CupertinoColors.white, fontWeight: FontWeight.w700)),
      );
    }

    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(middle: const Text('Análise da Prova'), previousPageTitle: 'Voltar'),
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: CupertinoColors.white, borderRadius: BorderRadius.circular(12)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Prova: $provaId', style: const TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 6),
                Text('Disciplina: $disciplina'),
              ]),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: statTile('Quantidade', '${detectedAnswers.length}')),
                const SizedBox(width: 8),
                Expanded(child: statTile('Acertos', '$corrects')),
                const SizedBox(width: 8),
                Expanded(child: statTile('Percent', '$percent%')),
              ],
            ),
            const SizedBox(height: 14),
            const Text('Detalhes por questão', style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            ...detectedAnswers.asMap().entries.map((entry) {
              final idx = entry.key;
              final detected = entry.value.toUpperCase();
              final correct = gabarito[idx];
              final isOk = detected == correct;
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: CupertinoColors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: isOk ? primary.withOpacity(.10) : CupertinoColors.systemGrey.withOpacity(.12)),
                ),
                child: Row(
                  children: [
                    numberCircle(idx + 1, bg: isOk ? primary : CupertinoColors.systemGrey),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('Questão ${idx + 1}', style: const TextStyle(fontWeight: FontWeight.w700)),
                        const SizedBox(height: 6),
                        Row(children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(color: primary.withOpacity(.06), borderRadius: BorderRadius.circular(8)),
                            child: Text('Detectada: $detected', style: TextStyle(color: primary, fontWeight: FontWeight.w700)),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(color: CupertinoColors.systemGrey.withOpacity(.08), borderRadius: BorderRadius.circular(8)),
                            child: Text('Gabarito: $correct'),
                          ),
                        ]),
                      ]),
                    ),
                    const SizedBox(width: 12),
                    Icon(isOk ? CupertinoIcons.check_mark_circled_solid : CupertinoIcons.clear_circled_solid,
                        color: isOk ? CupertinoColors.systemGreen : CupertinoColors.systemRed),
                  ],
                ),
              );
            }).toList(),
            const SizedBox(height: 12),
            CupertinoButton.filled(
              onPressed: () {
                Navigator.of(context).push(
                  CupertinoPageRoute(
                    builder: (_) => CorrigirResumoPage(
                      provaId: provaId,
                      disciplina: disciplina,
                      detectedAnswers: detectedAnswers,
                      corrects: corrects,
                      totalQuestions: detectedAnswers.length,
                    ),
                  ),
                );
              },
              child: const Text('Concluir e ir ao Resumo'),
            ),
            const SizedBox(height: 10),
            CupertinoButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Voltar sem concluir')),
          ],
        ),
      ),
    );
  }
}