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
    final colors = context.appColors;
    final scheme = Theme.of(context).colorScheme;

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
        gradient: const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [
            Color(0xFF1C1F27), // TODO: token'a taşınacak
            Color(0xFF16191F), // TODO: token'a taşınacak
          ],
        ),
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: colors.divider, width: 1),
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
                    colors.accent.withValues(alpha: 0.14),
                    colors.accent.withValues(alpha: 0),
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
                    color: colors.textSecondary,
                  ),
                ),
                const SizedBox(height: 6),
                // Büyük tutar — kuruş ayrı span ile küçük (26px) ve textSecondary
                RichText(
                  text: TextSpan(
                    children: [
                      TextSpan(
                        text: intPart,
                        style: AppTypography.balanceHero(scheme.onSurface),
                      ),
                      TextSpan(
                        text: decPart,
                        style: GoogleFonts.jetBrainsMono(
                          fontSize: 26,
                          fontWeight: FontWeight.w700,
                          color: colors.textSecondary,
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
                Container(height: 1, color: colors.divider),
                const SizedBox(height: 14),
                // Alt satır — iki sütun
                Row(
                  children: [
                    Expanded(
                      child: _StatColumn(
                        label: AppStrings.portfolioTotalCost,
                        value: formatTRY(totalCost),
                        valueColor: scheme.onSurface,
                        colors: colors,
                      ),
                    ),
                    Expanded(
                      child: _StatColumn(
                        label: AppStrings.portfolioProfitLoss,
                        value: formatChange(profitLoss),
                        valueColor: profitLoss >= 0 ? colors.up : colors.down,
                        colors: colors,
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
