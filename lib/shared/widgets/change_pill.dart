import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../core/theme/app_theme.dart';
import '../mock/price_direction.dart';

/// Fiyat değişim çipi — artış/düşüş/sabit üç varyant.
///
/// Renk + ok karakteri + yüzde değeri üçlüsü birlikte gösterilir;
/// renk körlüğü erişilebilirliği için renge tek başına güvenilmez.
class ChangePill extends StatelessWidget {
  final double percent;

  /// Verilmezse [percent] işaretinden hesaplanır (0 → flat).
  final PriceDirection? direction;

  /// Küçük versiyon — portföy satırında kullanılır (6×9 padding, 11px metin).
  final bool dense;

  /// Büyük versiyon — portföy özet kartında kullanılır
  /// (AppRadius.md, 7×11 padding, 15px metin).
  final bool large;

  const ChangePill({
    super.key,
    required this.percent,
    this.direction,
    this.dense = false,
    this.large = false,
  });

  static final _fmt = NumberFormat('#,##0.00', 'tr_TR');

  PriceDirection get _resolvedDirection {
    if (direction != null) return direction!;
    if (percent > 0) return PriceDirection.up;
    if (percent < 0) return PriceDirection.down;
    return PriceDirection.flat;
  }

  @override
  Widget build(BuildContext context) {
    final dir = _resolvedDirection;
    final colors = context.appColors;
    final numStr = _fmt.format(percent.abs());

    final Color bg;
    final Color fg;
    final String arrow;
    final String value;

    switch (dir) {
      case PriceDirection.up:
        bg = colors.up.withValues(alpha: 0.14);
        fg = colors.up;
        arrow = '▲';
        value = '+%$numStr';
      case PriceDirection.down:
        bg = colors.down.withValues(alpha: 0.14);
        fg = colors.down;
        arrow = '▼';
        value = '−%$numStr'; // U+2212 tipografik eksi
      case PriceDirection.flat:
        bg = colors.neutral.withValues(alpha: 0.12);
        fg = colors.neutral;
        arrow = '＝'; // U+FF1D fullwidth equals
        value = '%$numStr';
    }

    final vPad = dense ? 6.0 : 7.0;
    final hPad = dense ? 9.0 : 11.0;
    final fontSize = dense
        ? 11.0
        : large
        ? 15.0
        : 12.0;
    final radius = large ? AppRadius.md : AppRadius.sm;

    return Container(
      padding: EdgeInsets.symmetric(vertical: vPad, horizontal: hPad),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(radius),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            arrow,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 9,
              fontWeight: FontWeight.w600,
              color: fg,
              height: 1,
            ),
          ),
          const SizedBox(width: 4),
          Text(
            value,
            style: GoogleFonts.jetBrainsMono(
              fontSize: fontSize,
              fontWeight: FontWeight.w600,
              color: fg,
              height: 1,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
