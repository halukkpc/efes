import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/constants/app_icons.dart';
import '../../../../core/database/database.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/number_format.dart';
import '../../../../shared/mock/asset_category.dart';
import '../../../../shared/mock/price_direction.dart';
import '../../../../shared/widgets/asset_icon.dart';
import '../../data/models/price_with_status.dart';

/// Tek bir varlık fiyat satırı — kart içinde kullanılır.
///
/// Soldan sağa: [AssetIcon] · isim · Alış sütunu · Satış sütunu. "Alış/Satış"
/// etiketleri satır başına DEĞİL, listenin en üstünde tek sefer gösterilir
/// (bkz. prices_page `_PriceColumnHeader`). Her fiyat sütununun altında değişim
/// yüzdesi (yeşil ▲ / kırmızı ▼) — Truncgil alış/satış için ayrı değişim
/// vermediğinden iki sütun da aynı `changePercent`i gösterir.
class PriceRow extends StatelessWidget {
  final Asset asset;
  final PriceWithStatus price;

  /// Uzun basma → favori aç/kapa. Favori varlıklar başta bir yıldızla işaretlenir
  /// ve listede üste sıralanır.
  final VoidCallback? onLongPress;

  const PriceRow({
    super.key,
    required this.asset,
    required this.price,
    this.onLongPress,
  });

  /// Alış/Satış sütun genişliği — satırlar arası ve üst başlıkla hizalama için
  /// sabit. Geniş altın fiyatları (₺41.673,37 @15px) tek satıra sığacak kadar.
  static const double columnWidth = 94;

  /// İsim maks. genişliği — uzun adların ("İkibuçuk", "Sterlin") tek satıra
  /// sığması için. Fiyat sütunları sabit ve sağa yaslı olduğundan bu değeri
  /// büyütmek onları kaydırmaz; sadece isim ile fiyat arasındaki boşluğu doldurur.
  /// Dar ekranda Expanded taşmayı engeller (metin sarılır).
  static const double _nameMaxWidth = 98;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final quote = price.quote;
    // Gümüş (metal) altın gibi davranır; yalnızca döviz farklı biçimlenir.
    final isCurrency = asset.category == AssetCategory.currency;
    final currencySymbol = isCurrency ? asset.unit : '';
    // Ons altın uluslararası olarak dolar bazında kote edilir → $ ile gösterilir.
    final isOns = asset.id == 'ons';
    // Döviz makası çok küçük → 4 ondalık; altın/gümüş büyük → 2 ondalık.
    final String Function(double) fmtPrice = isOns
        ? formatUSD
        : (isCurrency ? formatTRY4 : formatTRY);
    // Altın/Gümüş kartında maden adı başlıkta zaten var → kısa ad ("Gram",
    // "Çeyrek"). Döviz tam adıyla kalır ("Dolar", "Sterlin").
    final displayName = isCurrency ? asset.name : asset.shortName;

    return InkWell(
      onLongPress: onLongPress,
      child: Padding(
        padding: const EdgeInsets.only(
          top: 12,
          bottom: 12,
          left: 0, // birimler (nokta/sembol) iyice sola yaslı
          right: AppSpacing.s3,
        ),
        child: Row(
          children: [
            // Favori işareti — sabit slot (hizalama kaymasın diye hep var).
            SizedBox(
              width: 14,
              child: asset.isFavorite
                  ? Icon(
                      AppIcons.star,
                      size: 12,
                      color: context.appColors.accent,
                    )
                  : null,
            ),
            AssetIcon(
              category: asset.category,
              currencySymbol: currencySymbol,
              size: isCurrency ? 30 : 10,
            ),
            const SizedBox(width: AppSpacing.s2),
            Expanded(
              child: Align(
                alignment: Alignment.centerLeft,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: _nameMaxWidth),
                  child: Text(
                    displayName,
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
              value: fmtPrice(quote.buy),
              percent: quote.changePercent,
              direction: quote.changeDirection,
            ),
            const SizedBox(width: AppSpacing.s2),
            _PriceColumn(
              value: fmtPrice(quote.sell),
              percent: quote.changePercent,
              direction: quote.changeDirection,
            ),
          ],
        ),
      ),
    );
  }
}

/// Tek fiyat sütunu: değer · değişim yüzdesi. Etiket üstteki başlıktan gelir.
class _PriceColumn extends StatelessWidget {
  final String value;
  final double percent;
  final PriceDirection direction;

  const _PriceColumn({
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
      width: PriceRow.columnWidth,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Çok geniş değerler (ör. Ons Altın ~₺190.000) sığması için küçülür;
          // normal değerler 15px kalır.
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerRight,
            child: Text(
              value,
              maxLines: 1,
              softWrap: false,
              style: GoogleFonts.jetBrainsMono(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: scheme.onSurface,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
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
