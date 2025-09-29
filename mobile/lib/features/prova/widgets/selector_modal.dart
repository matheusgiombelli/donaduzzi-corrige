import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:donaduzzi_corrige/core/theme/theme_extensions.dart';

/// Modal reutilizável com busca/lista para seleção de itens
class SelectorModal<T> extends ConsumerStatefulWidget {
  final String title;
  final List<T> items;
  final T? initial;
  final String Function(T) itemLabel;

  const SelectorModal({
    super.key,
    required this.title,
    required this.items,
    required this.itemLabel,
    this.initial,
  });

  @override
  ConsumerState<SelectorModal<T>> createState() => _SelectorModalState<T>();
}

class _SelectorModalState<T> extends ConsumerState<SelectorModal<T>> {
  String filter = '';
  late List<T> filtered;

  @override
  void initState() {
    super.initState();
    filtered = widget.items;
  }

  void _onSearchChanged(String v) {
    setState(() {
      filter = v.toLowerCase();
      filtered = widget.items
          .where((e) => widget.itemLabel(e).toLowerCase().contains(filter))
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = ref.colors;

    return Container(
      height: 460,
      color: colors.background,
      child: SafeArea(
        top: false,
        child: Column(
          children: [
            SizedBox(
              height: 52,
              child: Row(
                children: [
                  CupertinoButton(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Text('Cancelar', style: TextStyle(color: colors.primary)),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  Expanded(
                    child: Center(
                      child: Text(
                        widget.title,
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: colors.text,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 60), // Espaço para manter o título centralizado
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: CupertinoSearchTextField(onChanged: _onSearchChanged),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: filtered.isEmpty
                  ? Center(
                      child: Text(
                        'Nenhuma opção encontrada',
                        style: TextStyle(color: colors.muted),
                      ),
                    )
                  : ListView.separated(
                      itemCount: filtered.length,
                      separatorBuilder: (_, __) => Container(
                        height: 0.5,
                        color: colors.border,
                      ),
                      itemBuilder: (ctx, index) {
                        final item = filtered[index];
                        final label = widget.itemLabel(item);
                        return CupertinoButton(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          onPressed: () => Navigator.of(context).pop(item),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Flexible(
                                child: Text(
                                  label,
                                  style: TextStyle(fontSize: 16, color: colors.text),
                                ),
                              ),
                            ],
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
