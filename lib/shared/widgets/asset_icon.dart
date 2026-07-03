import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/theme/app_theme.dart';
import '../mock/asset_category.dart';

/// Varlık kategorisi ikonu.
///
/// [size] parametresiyle boyut seçilir; 12px eşiğin altı "küçük" kabul edilir.
/// Küçük modda altın daire, döviz çıplak sembol. Büyük modda her iki kategori
/// de arka planlı (daire / rounded-square) görünür.
class AssetIcon extends StatelessWidget {
  final AssetCategory category;

  /// Döviz/parite varlıkları için para birimi sembolü (`$`, `€`, `£` vb.).
  /// Altın kategorisinde kullanılmaz.
  final String currencySymbol;

  final double size;

  const AssetIcon({
    super.key,
    required this.category,
    this.currencySymbol = '',
    required this.size,
  });

  static const _smallThreshold = 12.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isSmall = size <= _smallThreshold;

    // Altın ve gümüş (metal) küçük renkli daire; sadece renk ayrışır
    // (altın = marka sarısı, gümüş = nötr gri).
    if (category == AssetCategory.gold || category == AssetCategory.metal) {
      final dotColor = category == AssetCategory.gold
          ? colors.accent
          : colors.neutral;
      return Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
      );
    }

    // currency / parity — küçük: salt karakter, büyük: arka planlı kutu
    if (isSmall) {
      return SizedBox(
        width: size,
        height: size,
        child: Center(
          child: Text(
            currencySymbol,
            style: GoogleFonts.jetBrainsMono(
              fontSize: size * 0.85,
              fontWeight: FontWeight.w700,
              color: colors.accent,
              height: 1,
            ),
          ),
        ),
      );
    }

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: colors.accent.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Center(
        child: Text(
          currencySymbol,
          style: GoogleFonts.jetBrainsMono(
            fontSize: size * 0.44,
            fontWeight: FontWeight.w700,
            color: colors.accent,
            height: 1,
          ),
        ),
      ),
    );
  }
}
