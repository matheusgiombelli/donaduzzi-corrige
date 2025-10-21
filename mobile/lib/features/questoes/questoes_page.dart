import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/theme_extensions.dart';
import '../prova/models/question.dart';
import 'visualizar_questoes_materia_page.dart';
import 'widgets/materia_card.dart';

/// Pagina das questoes: lista materias e permite filtrar por nome.
class QuestoesPage extends ConsumerStatefulWidget {
  const QuestoesPage({super.key});

  @override
  ConsumerState<QuestoesPage> createState() => _QuestoesPageState();
}

class _QuestoesPageState extends ConsumerState<QuestoesPage> {
  static const List<Map<String, dynamic>> _materias = [
    {'nome': 'Calculo I', 'count': 24, 'area': 'TI'},
    {'nome': 'Calculo II', 'count': 18, 'area': 'TI'},
    {'nome': 'Algoritmos e Logica', 'count': 32, 'area': 'TI'},
    {'nome': 'Banco de Dados', 'count': 14, 'area': 'TI'},
    {'nome': 'Direito Constitucional', 'count': 9, 'area': 'Direito'},
    {'nome': 'Farmacologia Clinica', 'count': 27, 'area': 'Farmácia'},
    {'nome': 'Matematica Discreta', 'count': 16, 'area': 'TI'},
    {'nome': 'Bioquimica Geral', 'count': 11, 'area': 'Eng. Bioprocessos'},
    {'nome': 'Psicologia Organizacional', 'count': 7, 'area': 'Administração'},
    {'nome': 'Anatomia Humana', 'count': 20, 'area': 'Saúde'},
    {'nome': 'Fisiologia', 'count': 5, 'area': 'Saúde'},
    {'nome': 'Microbiologia', 'count': 13, 'area': 'Farmácia'},
    {'nome': 'Administracao Financeira', 'count': 8, 'area': 'Administração'},
    {'nome': 'Estatistica Aplicada', 'count': 22, 'area': 'TI'},
    {'nome': 'Gestao de Projetos', 'count': 10, 'area': 'Administração'},
  ];

  String _searchQuery = '';

  void _onSearchChanged(String value) {
    setState(() {
      _searchQuery = value.trim().toLowerCase();
    });
  }

  List<Map<String, dynamic>> get _filteredMaterias {
    if (_searchQuery.isEmpty) {
      return List<Map<String, dynamic>>.from(_materias);
    }

    return _materias
        .where(
          (materia) {
            final nome = (materia['nome'] as String).toLowerCase();
            return nome.contains(_searchQuery);
          },
        )
        .toList();
  }

  Map<String, int> get _questoesPorMateria => {
        for (final materia in _materias)
          materia['nome'] as String: materia['count'] as int,
      };

  @override
  Widget build(BuildContext context) {
    final colors = ref.colors;
    return CupertinoPageScaffold(
      backgroundColor: colors.background,
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const SizedBox(height: 12),
            CupertinoSearchTextField(
              onChanged: _onSearchChanged,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              backgroundColor: colors.surface,
              itemColor: colors.muted,
              style: TextStyle(color: colors.text),
            ),
            const SizedBox(height: 16),
            if (_filteredMaterias.isEmpty)
              Container(
                padding: const EdgeInsets.symmetric(vertical: 32),
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: colors.border.withValues(alpha: 0.2),
                  ),
                ),
                child: Center(
                  child: Text(
                    'Nenhuma materia encontrada.',
                    style: TextStyle(
                      color: colors.muted,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              )
            else
              ..._filteredMaterias.map(
                (materia) => MateriaCard(
                  titulo: materia['nome'] as String,
                  count: materia['count'] as int,
                  area: materia['area'] as String,
                  onOpen: () {
                    final totalQuestoes = materia['count'] as int;
                    final sampleQuestoes =
                        totalQuestoes > 50 ? 50 : totalQuestoes;
                    final questoesGeradas = List<Question>.generate(
                      sampleQuestoes,
                      (index) {
                        final numero = index + 1;
                        final alternativas = List<String>.generate(
                          5,
                          (altIndex) =>
                              'Alternativa ${String.fromCharCode(65 + altIndex)} para questão $numero',
                        );
                        return Question(
                          title: '${materia['nome']} - Questão $numero',
                          statement:
                              'Enunciado exemplo para a questão $numero da matéria ${materia['nome']}.',
                          type: QuestionType.mcq,
                          alternatives: alternativas,
                          correctIndex: numero % alternativas.length,
                          weight: Weight.values[numero % Weight.values.length],
                        );
                      },
                    );

                    Navigator.of(context).push(
                      CupertinoPageRoute<void>(
                        builder: (_) => VisualizarQuestoesMateriaPage(
                          materia: materia['nome'] as String,
                          questoes: questoesGeradas,
                          questoesPorMateria: _questoesPorMateria,
                        ),
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}
