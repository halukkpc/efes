import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/database/database.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/number_format.dart';
import '../../../../shared/mock/asset_category.dart';
import '../../../../shared/widgets/asset_icon.dart';
import '../../../../shared/widgets/change_pill.dart';
import '../../data/models/price_with_status.dart';

/// Tek bir varlık fiyat satırı — kart içinde kullanılır.
///
/// Yapı: [AssetIcon] · isim + alış fiyatı ↔ satış fiyatı + [ChangePill]
/// Döviz sembolü DB'de ayrı alan olmadığından currency `unit`'inden alınır
/// (seed: usd_try→$, eur_try→€, gbp_try→£).
class PriceRow extends StatelessWidget {
  final Asset asset;
  final PriceWithStatus price;

  const PriceRow({super.key, required this.asset, required this.price});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final scheme = Theme.of(context).colorScheme;
    final quote = price.quote;
    final isGold = asset.category == AssetCategory.gold;
    final currencySymbol = isGold ? '' : asset.unit;

    return Padding(
      padding: const EdgeInsets.symmetric(
        vertical: 14,
        horizontal: AppSpacing.s4,
      ),
      child: Row(
        children: [
          AssetIcon(
            category: asset.category,
            currencySymbol: currencySymbol,
            size: isGold ? 9 : 36,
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
                  '${AppStrings.buyLabel} ${formatTRY(quote.buy)}',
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
                formatTRY(quote.sell),
                style: AppTypography.rowPrice(scheme.onSurface),
              ),
              const SizedBox(height: 4),
              ChangePill(
                percent: quote.changePercent,
                direction: quote.changeDirection,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
