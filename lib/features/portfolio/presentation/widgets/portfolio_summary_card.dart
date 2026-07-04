import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/number_format.dart';
import '../../../../shared/widgets/change_pill.dart';

/// Portföy ekranı üst özet kartı.
/// Toplam değer (büyük rakam), kâr/zarar yüzdesi (çip), maliyet ve kâr/zarar ₺.
class PortfolioSummaryCard extends StatelessWidget {
  final double totalValue;
  final double totalCost;

  /// Toplam kâr/zarar (₺) — totalValue − totalCost.
  final double profitLoss;

  /// Toplam kâr/zarar yüzdesi.
  final double profitLossPercent;

  const PortfolioSummaryCard({
    super.key,
    required this.totalValue,
    required this.totalCost,
    required this.profitLoss,
    required this.profitLossPercent,
  });

  @override
  Widget build(BuildContext context) {
    // Kart tema duyarlı: koyu temada koyu gradient, açık temada beyaz yüzey.
    // Renk tokenları aktif temadan gelir — açık temada siyah kart kalmaz.
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final onCard = isDark ? AppColors.dark : AppColors.light;
    final onCardPrimary = isDark
        ? const Color(0xFFF2F4F7)
        : const Color(0xFF14171C);
    final gradientColors = isDark
        ? const [Color(0xFF1C1F27), Color(0xFF16191F)]
        : const [Color(0xFFFFFFFF), Color(0xFFF7F5F0)];

    // "₺44.323,25" → intPart: "₺44.323" + decPart: ",25"
    final formatted = formatTRY(totalValue);
    final commaIdx = formatted.lastIndexOf(',');
    final intPart = formatted.substring(0, commaIdx);
    final decPart = formatted.substring(commaIdx);

    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s4,
        vertical: AppSpacing.s3,
      ),
      decoration: BoxDecoration(
        // Gradient arka plan — 165° yaklaşık: sağ üstten sol alta
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: gradientColors,
        ),
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: onCard.divider, width: 1),
      ),
      child: Stack(
        children: [
          // Sağ üst altın radial halo
          Positioned(
            top: -48,
            right: -48,
            child: Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    onCard.accent.withValues(alpha: 0.14),
                    onCard.accent.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
          ),
          // Kart içeriği
          Padding(
            padding: const EdgeInsets.all(
              22,
            ), // TODO: spacing.s5.5? token'a değerlendirilecek
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Başlık
                Text(
                  AppStrings.portfolioTotalValue,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: onCard.textSecondary,
                  ),
                ),
                const SizedBox(height: 6),
                // Büyük tutar — kuruş ayrı span ile küçük (26px) ve textSecondary
                RichText(
                  text: TextSpan(
                    children: [
                      TextSpan(
                        text: intPart,
                        style: AppTypography.balanceHero(onCardPrimary),
                      ),
                      TextSpan(
                        text: decPart,
                        style: GoogleFonts.jetBrainsMono(
                          fontSize: 26,
                          fontWeight: FontWeight.w700,
                          color: onCard.textSecondary,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                // Kâr/zarar yüzdesi çipi (büyük varyant)
                ChangePill(percent: profitLossPercent, large: true),
                const SizedBox(height: 16),
                // Divider
                Container(height: 1, color: onCard.divider),
                const SizedBox(height: 14),
                // Alt satır — iki sütun
                Row(
                  children: [
                    Expanded(
                      child: _StatColumn(
                        label: AppStrings.portfolioTotalCost,
                        value: formatTRY(totalCost),
                        valueColor: onCardPrimary,
                        colors: onCard,
                      ),
                    ),
                    Expanded(
                      child: _StatColumn(
                        label: AppStrings.portfolioProfitLoss,
                        value: formatChange(profitLoss),
                        valueColor: profitLoss >= 0 ? onCard.up : onCard.down,
                        colors: onCard,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatColumn extends StatelessWidget {
  final String label;
  final String value;
  final Color valueColor;
  final AppColors colors;

  const _StatColumn({
    required this.label,
    required this.value,
    required this.valueColor,
    required this.colors,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTypography.caption(colors.textSecondary)),
        const SizedBox(height: 2),
        Text(
          value,
          style: GoogleFonts.jetBrainsMono(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: valueColor,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}
