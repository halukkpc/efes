import '../../../../core/database/database.dart';

/// DB'den gelen [PriceQuote] + türetilmiş tazelik durumu.
///
/// UI bu modeli tüketir; stale rozeti [isStale] üzerinden çizilir
/// ("Yanlış fiyat gösterme" prensibi — veri 2 dakikadan eskiyse turuncu damga).
class PriceWithStatus {
  final PriceQuote quote;

  /// Veri [PriceRepository.staleThreshold]'dan (varsayılan 2 dk) daha eski mi.
  final bool isStale;

  const PriceWithStatus({required this.quote, required this.isStale});

  String get assetId => quote.assetId;
  DateTime get updatedAt => quote.updatedAt;

  /// Verinin verilen [now] anına göre yaşı.
  Duration ageAt(DateTime now) => now.difference(quote.updatedAt);

  /// [quote]'un tazeliğini [now] anına göre hesaplayıp modeli üretir.
  ///
  /// [forceStale] true ise yaş eşiğin altında olsa bile stale sayılır — kaynağın
  /// (altinapi) kendi bildirdiği "verim eski" sinyali (`sourceStale`) için;
  /// bkz. [PriceRepository].
  factory PriceWithStatus.compute(
    PriceQuote quote, {
    required Duration staleThreshold,
    required DateTime now,
    bool forceStale = false,
  }) {
    final isStale =
        forceStale || now.difference(quote.updatedAt) > staleThreshold;
    return PriceWithStatus(quote: quote, isStale: isStale);
  }
}
