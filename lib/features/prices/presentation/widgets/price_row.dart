import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/database/database.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/number_format.dart';
import '../../../../shared/mock/asset_category.dart';
import '../../../../shared/mock/price_direction.dart';
import '../../../../shared/widgets/asset_icon.dart';
import '../../data/models/price_with_status.dart';

/// Tek bir varlık fiyat satırı — kart içinde kullanılır.
///
/// Soldan sağa hizalı düzen: [AssetIcon] · isim · Alış sütunu · Satış sütunu.
/// Her fiyat sütununun altında değişim yüzdesi (yeşil ▲ / kırmızı ▼). Truncgil
/// alış/satış için ayrı değişim vermediğinden iki sütun da aynı `changePercent`i
/// gösterir. Döviz sembolü DB'de ayrı alan olmadığından currency `unit`'inden
/// alınır (seed: usd_try→$, eur_try→€, gbp_try→£).
class PriceRow extends StatelessWidget {
  final Asset asset;
  final PriceWithStatus price;

  const PriceRow({super.key, required this.asset, required this.price});

  /// Alış/Satış sütun genişliği — satırlar arası dikey hizalama için sabit.
  /// Geniş altın fiyatları (₺41.673,37) tek satıra sığacak kadar.
  static const double _columnWidth = 94;

  /// İsim maks. genişliği — altın isimleri ("Gram Altın") hep 2 satıra sarsın
  /// diye kısıtlı; kalan yer fiyat sütunlarına gider.
  static const double _nameMaxWidth = 74;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final quote = price.quote;
    final isGold = asset.category == AssetCategory.gold;
    final currencySymbol = isGold ? '' : asset.unit;
    // Döviz makası çok küçük → 4 ondalık; altın büyük → 2 ondalık.
    final String Function(double) fmtPrice = isGold ? formatTRY : formatTRY4;

    return Padding(
      padding: const EdgeInsets.symmetric(
        vertical: 12,
        horizontal: AppSpacing.s3,
      ),
      child: Row(
        children: [
          AssetIcon(
            category: asset.category,
            currencySymbol: currencySymbol,
            size: isGold ? 10 : 30,
          ),
          const SizedBox(width: AppSpacing.s2),
          Expanded(
            child: Align(
              alignment: Alignment.centerLeft,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: _nameMaxWidth),
                child: Text(
                  asset.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    height: 1.15,
                    color: scheme.onSurface,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.s2),
          _PriceColumn(
            label: AppStrings.buyLabel,
            value: fmtPrice(quote.buy),
            percent: quote.changePercent,
            direction: quote.changeDirection,
          ),
          const SizedBox(width: AppSpacing.s2),
          _PriceColumn(
            label: AppStrings.sellLabel,
            value: fmtPrice(quote.sell),
            percent: quote.changePercent,
            direction: quote.changeDirection,
          ),
        ],
      ),
    );
  }
}

/// Tek fiyat sütunu: etiket (Alış/Satış) · değer · değişim yüzdesi.
class _PriceColumn extends StatelessWidget {
  final String label;
  final String value;
  final double percent;
  final PriceDirection direction;

  const _PriceColumn({
    required this.label,
    required this.value,
    required this.percent,
    required this.direction,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final scheme = Theme.of(context).colorScheme;

    final (arrow, color, sign) = switch (direction) {
      PriceDirection.up => ('▲', colors.up, '+'),
      PriceDirection.down => ('▼', colors.down, '−'), // U+2212
      PriceDirection.flat => ('＝', colors.neutral, ''),
    };

    return SizedBox(
      width: PriceRow._columnWidth,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: colors.textSecondary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            maxLines: 1,
            softWrap: false,
            overflow: TextOverflow.visible,
            style: GoogleFonts.jetBrainsMono(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: scheme.onSurface,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 3),
          Text(
            '$arrow $sign${formatPercent(percent)}',
            style: GoogleFonts.jetBrainsMono(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: color,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
