import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/app_theme.dart';

/// Çevirici giriş kartı — altın veya TL tarafı.
/// Statik gösterim; etkileşim yok.
class ConverterField extends StatelessWidget {
  final String label;
  final String value;
  final String assetName;

  /// true → altın: nokta accent rengi; false → döviz/TL: nokta textSecondary.
  final bool isGold;

  /// Birim veya sembol — ilerideki etkileşimli alan için ayrılmış.
  final String unitOrSymbol;

  const ConverterField({
    super.key,
    required this.label,
    required this.value,
    required this.assetName,
    required this.isGold,
    required this.unitOrSymbol,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final scheme = Theme.of(context).colorScheme;
    final bg = Theme.of(context).scaffoldBackgroundColor;

    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: colors.divider, width: 1),
      ),
      child: Row(
        children: [
          // Sol: etiket + büyük rakam
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: colors.textSecondary,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  value,
                  style: AppTypography.balanceMedium(scheme.onSurface),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          // Sağ: varlık seçici çip
          _AssetChip(
            name: assetName,
            dotColor: isGold ? colors.accent : colors.textSecondary,
            colors: colors,
            scheme: scheme,
          ),
        ],
      ),
    );
  }
}

class _AssetChip extends StatelessWidget {
  final String name;
  final Color dotColor;
  final AppColors colors;
  final ColorScheme scheme;

  const _AssetChip({
    required this.name,
    required this.dotColor,
    required this.colors,
    required this.scheme,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      decoration: BoxDecoration(
        color: const Color(
          0xFF1E222A,
        ), // TODO: token'a taşınacak (surfaceElevated)
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: colors.divider, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // 8×8 renk noktası
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            name,
            style: AppTypography.button(
              scheme.onSurface,
            ).copyWith(fontSize: 13),
          ),
          const SizedBox(width: 4),
          Text(
            '▾',
            style: TextStyle(fontSize: 11, color: colors.textSecondary),
          ),
        ],
      ),
    );
  }
}
