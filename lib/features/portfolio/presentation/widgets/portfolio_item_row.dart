import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/number_format.dart';
import '../../../../shared/mock/mock_data.dart';
import '../../../../shared/widgets/asset_icon.dart';
import '../../../../shared/widgets/change_pill.dart';

/// Portföy kalem satırı — 36×36 ikon + isim/maliyet + anlık değer + P&L çipi.
class PortfolioItemRow extends StatelessWidget {
  final MockAsset asset;
  final MockPriceQuote quote;
  final MockPortfolioItem item;

  const PortfolioItemRow({
    super.key,
    required this.asset,
    required this.quote,
    required this.item,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final scheme = Theme.of(context).colorScheme;

    final currentValue = item.amount * quote.sell;
    final costBasis = item.amount * item.avgCostTry;
    final profit = currentValue - costBasis;
    final profitPercent = costBasis > 0 ? (profit / costBasis * 100) : 0.0;

    return Padding(
      padding: const EdgeInsets.symmetric(
        vertical: 15,
        horizontal: AppSpacing.s4,
      ),
      child: Row(
        children: [
          AssetIcon(
            category: asset.category,
            currencySymbol: asset.currencySymbol ?? '',
            size: 36,
          ),
          const SizedBox(width: AppSpacing.s3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  asset.name,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: scheme.onSurface,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${formatAmount(item.amount)} ${asset.unit}'
                  ' · ${AppStrings.portfolioAverageCostPrefix} ${formatTRY(item.avgCostTry)}',
                  style: GoogleFonts.jetBrainsMono(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: colors.textSecondary,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.s2),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                formatTRY(currentValue),
                style: AppTypography.rowPrice(scheme.onSurface),
              ),
              const SizedBox(height: 4),
              ChangePill(percent: profitPercent, dense: true),
            ],
          ),
        ],
      ),
    );
  }
}
