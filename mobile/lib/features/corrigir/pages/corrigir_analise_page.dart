// lib/features/corrigir/pages/corrigir_analise_page.dart
import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import 'package:donaduzzi_corrige/core/theme/theme_extensions.dart';
import 'package:donaduzzi_corrige/core/widgets/app_page_scaffold.dart';
import '../models/scan_data.dart';
import 'corrigir_resumo_page.dart';

class CorrigirAnalisePage extends ConsumerWidget {
  final String provaId;
  final String disciplina;
  final List<String> detectedAnswers;
  final GabaritoImage? gabaritoImage;

  const CorrigirAnalisePage({
    super.key,
    required this.provaId,
    required this.disciplina,
    required this.detectedAnswers,
    this.gabaritoImage,
  });

  List<String> _mockGabarito(int n) {
    final options = ['A', 'B', 'C', 'D', 'E'];
    return List.generate(n, (i) => options[i % options.length]);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = ref.colors;
    final gabarito = _mockGabarito(detectedAnswers.length);

    int corrects = 0;
    for (var i = 0; i < detectedAnswers.length; i++) {
      if (detectedAnswers[i].toUpperCase() == gabarito[i]) corrects++;
    }
    final percent = detectedAnswers.isEmpty
        ? 0
        : (corrects / detectedAnswers.length * 100).round();

    Widget statTile(String title, String value) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: colors.primary.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(fontSize: 12, color: colors.muted),
            ),
            const SizedBox(height: 6),
            Text(
              value,
              style: TextStyle(
                color: colors.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      );
    }

    Widget numberCircle(int value, {required bool isCorrect}) {
      final bgColor = isCorrect ? colors.primary : colors.muted;
      return Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(color: bgColor, shape: BoxShape.circle),
        alignment: Alignment.center,
        child: Text(
          '$value',
          style: TextStyle(
            color: colors.surface,
            fontWeight: FontWeight.w700,
          ),
        ),
      );
    }

    return AppPageScaffold(
      title: 'Análise da Prova',
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Card de informações da prova
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: colors.text.withValues(alpha: 0.05),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Prova: $provaId',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: colors.text,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Disciplina: $disciplina',
                  style: TextStyle(color: colors.text),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Imagem do gabarito capturado (se existir)
          if (gabaritoImage != null) ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: colors.text.withValues(alpha: 0.05),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        PhosphorIconsRegular.image,
                        color: colors.primary,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Gabarito Capturado',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: colors.text,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.file(
                      gabaritoImage!.imageFile,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],

          // Estatísticas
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

          // Título da seção
          Text(
            'Detalhes por questão',
            style: TextStyle(
              fontWeight: FontWeight.w700,
              color: colors.text,
            ),
          ),
          const SizedBox(height: 8),

          // Lista de questões
          ...detectedAnswers.asMap().entries.map((entry) {
            final idx = entry.key;
            final detected = entry.value.toUpperCase();
            final correct = gabarito[idx];
            final isOk = detected == correct;

            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isOk
                      ? colors.primary.withValues(alpha: 0.10)
                      : colors.border,
                ),
                boxShadow: [
                  BoxShadow(
                    color: colors.text.withValues(alpha: 0.03),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  numberCircle(idx + 1, isCorrect: isOk),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Questão ${idx + 1}',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: colors.text,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: colors.primary.withValues(alpha: 0.06),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                'Detectada: $detected',
                                style: TextStyle(
                                  color: colors.primary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: colors.muted.withValues(alpha: 0.08),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                'Gabarito: $correct',
                                style: TextStyle(color: colors.text),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Icon(
                    isOk
                        ? PhosphorIconsRegular.checkCircle
                        : PhosphorIconsRegular.xCircle,
                    color: isOk
                        ? CupertinoColors.systemGreen
                        : CupertinoColors.systemRed,
                  ),
                ],
              ),
            );
          }),
          const SizedBox(height: 12),

          // Botão de concluir
          CupertinoButton(
            padding: EdgeInsets.zero,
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
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: BoxDecoration(
                color: colors.primary,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'Concluir e ir ao Resumo',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: colors.surface,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          CupertinoButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(
              'Voltar sem concluir',
              style: TextStyle(color: colors.primary),
            ),
          ),
        ],
      ),
    );
  }
}