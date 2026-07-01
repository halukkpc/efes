import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/database/database.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/number_format.dart';
import '../../../../shared/mock/asset_category.dart';
import '../../../../shared/widgets/asset_icon.dart';
import '../../../../shared/widgets/change_pill.dart';

/// Portföy kalem satırı — 36×36 ikon + isim/maliyet + anlık değer + P&L çipi.
///
/// [quote] null olabilir (fiyat henüz gelmemiş) → satış fiyatı 0 kabul edilir.
/// Döviz sembolü DB'de ayrı alan olmadığından currency `unit`'inden alınır.
class PortfolioItemRow extends StatelessWidget {
  final Asset asset;
  final PriceQuote? quote;
  final PortfolioItem item;

  /// Dokunma → düzenle, uzun basma → sil (SnackBar + Geri Al).
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  const PortfolioItemRow({
    super.key,
    required this.asset,
    required this.quote,
    required this.item,
    this.onTap,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final scheme = Theme.of(context).colorScheme;

    final sell = quote?.sell ?? 0.0;
    final currentValue = item.amount * sell;
    final costBasis = item.amount * item.avgCostTry;
    final profit = currentValue - costBasis;
    final profitPercent = costBasis > 0 ? (profit / costBasis * 100) : 0.0;
    final currencySymbol = asset.category == AssetCategory.currency
        ? asset.unit
        : '';

    return InkWell(
      onTap: onTap,
      onLongPress: onLongPress,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          vertical: 15,
          horizontal: AppSpacing.s4,
        ),
        child: Row(
          children: [
            AssetIcon(
              category: asset.category,
              currencySymbol: currencySymbol,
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
                      fontSize: 18,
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
      ),
    );
  }
}
