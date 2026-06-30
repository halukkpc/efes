import 'package:flutter/material.dart';

import '../../../../core/constants/app_icons.dart';
import '../../../../core/theme/app_theme.dart';

/// Altın ↔ TL tarafını değiştiren altın yuvarlak buton.
///
/// 4px kalınlığında `scaffoldBackgroundColor` dış kenar — kartların üzerinde
/// "yüzen" etki için negatif margin yerine dış Container border kullanılır.
class ConverterSwapButton extends StatelessWidget {
  final VoidCallback onTap;

  const ConverterSwapButton({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final bg = Theme.of(context).scaffoldBackgroundColor;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          // Dış kenar scaffold bg rengiyle — kart sınırlarından görsel ayrım
          border: Border.all(width: 4, color: bg),
        ),
        child: Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: colors.accent,
            shape: BoxShape.circle,
          ),
          child: Icon(
            AppIcons.swapDown,
            size: 18,
            color: Theme.of(context).colorScheme.onPrimary,
          ),
        ),
      ),
    );
  }
}
