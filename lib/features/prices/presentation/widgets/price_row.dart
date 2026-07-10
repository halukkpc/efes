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
/// Üst satır tek çizgide: [AssetIcon] · isim · Alış sütunu · Satış sütunu —
/// isim ile fiyatlar dikeyde ortalanıp aynı hizaya oturur. "Alış/Satış"
/// etiketleri satır başına DEĞİL, listenin en üstünde tek sefer gösterilir
/// (bkz. prices_page `_PriceColumnHeader`). Günlük fark (yeşil ▲ / kırmızı ▼)
/// altta ayrı bir satırda, ismin altına hizalı görünür — kaynak kapanışına
/// göre hesaplanır (kapanış tutarlıysa; bayat kapanış filtresi ve açılış
/// fallback'i için bkz. PriceRepository.refresh).
class PriceRow extends StatefulWidget {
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

  /// Favori slotu (14) + varlık ikonu + isim-fiyat arası boşluk (s2) —
  /// alttaki günlük fark etiketi bu kadar içeriden başlar, ismin SOL
  /// kenarıyla aynı hizada durur.
  static double _changeIndent(bool isCurrency) =>
      14 + (isCurrency ? 30 : 10) + AppSpacing.s2;

  @override
  State<PriceRow> createState() => _PriceRowState();
}

class _PriceRowState extends State<PriceRow>
    with SingleTickerProviderStateMixin {
  // Her fiyat yenilemesinde satır kısa bir "flash" ile vurgulanır: yükselen
  // fiyat yeşil, düşen kırmızı yanar (~anlık dolar), kısa süre tutar, sonra
  // yavaşça söner. Değer değişmediyse flash tetiklenmez.
  late final AnimationController _flash = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  // 0→1 hızlı yükselir, bir süre tam kalır, sonra yavaşça 0'a söner.
  late final Animation<double> _alpha = TweenSequence<double>([
    TweenSequenceItem(
      tween: Tween(
        begin: 0.0,
        end: 1.0,
      ).chain(CurveTween(curve: Curves.easeOut)),
      weight: 12,
    ),
    TweenSequenceItem(tween: ConstantTween(1.0), weight: 33),
    TweenSequenceItem(
      tween: Tween(
        begin: 1.0,
        end: 0.0,
      ).chain(CurveTween(curve: Curves.easeInOut)),
      weight: 55,
    ),
  ]).animate(_flash);

  // O anki flash'ın yönü (yeşil/kırmızı). null → flash yok.
  PriceDirection? _flashDir;

  static const double _maxFlashAlpha = 0.30;

  @override
  void didUpdateWidget(PriceRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    final dir = _changeSince(oldWidget.price.quote, widget.price.quote);
    if (dir != null) {
      _flashDir = dir;
      _flash.forward(from: 0);
    }
  }

  /// Bir önceki kotasyona göre değişim yönü — önce alış, eşitse satış kıyaslanır.
  /// Değişim yoksa null (flash tetiklenmez).
  PriceDirection? _changeSince(PriceQuote oldQ, PriceQuote newQ) {
    var c = newQ.buy.compareTo(oldQ.buy);
    if (c == 0) c = newQ.sell.compareTo(oldQ.sell);
    if (c > 0) return PriceDirection.up;
    if (c < 0) return PriceDirection.down;
    return null;
  }

  @override
  void dispose() {
    _flash.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final colors = context.appColors;
    final asset = widget.asset;
    final quote = widget.price.quote;
    // Gümüş (metal) altın gibi davranır; yalnızca döviz farklı biçimlenir.
    final isCurrency = asset.category == AssetCategory.currency;
    final currencySymbol = isCurrency ? asset.unit : '';
    // Döviz makası çok küçük → 4 ondalık; altın/gümüş büyük → 2 ondalık.
    final String Function(double) fmtPrice = isCurrency
        ? formatTRY4
        : formatTRY;
    // Altın/Gümüş kartında maden adı başlıkta zaten var → kısa ad ("Gram",
    // "Çeyrek"). Döviz tam adıyla kalır ("Dolar", "Sterlin").
    final displayName = isCurrency ? asset.name : asset.shortName;

    // İçerik animasyondan bağımsız → bir kez kurulup AnimatedBuilder'a child
    // olarak verilir (her karede yeniden inşa edilmez).
    final content = InkWell(
      onLongPress: widget.onLongPress,
      child: Padding(
        padding: const EdgeInsets.only(
          top: 12,
          bottom: 12,
          left: 0, // birimler (nokta/sembol) iyice sola yaslı
          right: AppSpacing.s3,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Üst çizgi: isim + Alış + Satış — hepsi aynı hizada, tek satır.
            Row(
              children: [
                // Favori işareti — sabit slot (hizalama kaymasın diye hep var).
                SizedBox(
                  width: 14,
                  child: asset.isFavorite
                      ? Icon(AppIcons.star, size: 12, color: colors.accent)
                      : null,
                ),
                AssetIcon(
                  category: asset.category,
                  currencySymbol: currencySymbol,
                  size: isCurrency ? 30 : 10,
                ),
                const SizedBox(width: AppSpacing.s2),
                Expanded(
                  child: Text(
                    displayName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: scheme.onSurface,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.s2),
                _PriceColumn(value: fmtPrice(quote.buy)),
                const SizedBox(width: AppSpacing.s2),
                _PriceColumn(value: fmtPrice(quote.sell)),
              ],
            ),
            const SizedBox(height: 3),
            // Alt çizgi: günlük fark — ismin sol kenarıyla aynı hizada.
            Padding(
              padding: EdgeInsets.only(
                left: PriceRow._changeIndent(isCurrency),
              ),
              child: _ChangeLabel(
                percent: quote.changePercent,
                direction: quote.changeDirection,
              ),
            ),
          ],
        ),
      ),
    );

    return AnimatedBuilder(
      animation: _alpha,
      builder: (context, child) {
        final base = switch (_flashDir) {
          PriceDirection.up => colors.up,
          PriceDirection.down => colors.down,
          _ => null,
        };
        final bg = base == null
            ? Colors.transparent
            : base.withValues(alpha: _alpha.value * _maxFlashAlpha);
        return Material(color: bg, child: child);
      },
      child: content,
    );
  }
}

/// Tek fiyat sütunu — yalnızca değer. Etiket üstteki başlıktan, günlük fark
/// ismin altındaki [_ChangeLabel]'dan gelir.
class _PriceColumn extends StatelessWidget {
  final String value;

  const _PriceColumn({required this.value});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return SizedBox(
      width: PriceRow.columnWidth,
      // Çok geniş değerler (ör. Ons Altın ~₺190.000) sığması için küçülür;
      // normal değerler 15px kalır.
      child: FittedBox(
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
    );
  }
}

/// İsim altındaki günlük fark — ok + işaret + renk üçlüsüyle (artış/düşüş
/// asla yalnız renkle gösterilmez). Değer kaynak kapanışına göre hesaplanır
/// (tutarlıysa — bayat kapanış filtresi için bkz. PriceRepository.refresh).
class _ChangeLabel extends StatelessWidget {
  final double percent;
  final PriceDirection direction;

  const _ChangeLabel({required this.percent, required this.direction});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    final (arrow, color, sign) = switch (direction) {
      PriceDirection.up => ('▲', colors.up, '+'),
      PriceDirection.down => ('▼', colors.down, '−'), // U+2212
      PriceDirection.flat => ('＝', colors.neutral, ''),
    };

    return Text(
      '$arrow $sign${formatPercent(percent)}',
      style: GoogleFonts.jetBrainsMono(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        color: color,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    );
  }
}
