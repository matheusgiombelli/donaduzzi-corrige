import 'package:flutter/cupertino.dart';
import '../../../../core/theme/app_colors.dart';

class MateriaCard extends StatelessWidget {
  final String titulo;
  final VoidCallback onOpen;
  final VoidCallback onHelp;
  
  const MateriaCard({
    super.key,
    required this.titulo,
    required this.onOpen,
    required this.onHelp,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: CupertinoColors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [BoxShadow(color: Color(0x14000000), blurRadius: 6, offset: Offset(0, 2))],
      ),
      child: CupertinoButton(
        padding: const EdgeInsets.all(16),
        onPressed: onOpen,
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.light.secondary,
                borderRadius: BorderRadius.circular(12)
              ),
              child: Icon(
                CupertinoIcons.book_fill,
                color: AppColors.light.primary,
                size: 22
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                titulo,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)
              )
            ),
            CupertinoButton(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              onPressed: onHelp,
              child: Icon(
                CupertinoIcons.info,
                color: AppColors.light.muted
              )
            ),
            const SizedBox(width: 6),
            const Icon(CupertinoIcons.chevron_forward),
          ],
        ),
      ),
    );
  }
}