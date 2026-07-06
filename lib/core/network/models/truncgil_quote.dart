class TruncgilQuote {
  final double buying;
  final double selling;

  /// Günün açılış fiyatı — worker'ın her gün 00:00'da kaydettiği referans
  /// (bkz. efes-price-proxy worker'ının `scheduled` handler'ı). null ise
  /// worker henüz bir açılış yazmamış (ör. servis yeni kuruldu) — bu durumda
  /// PriceRepository o anki fiyatı geçici açılış kabul eder (% değişim 0
  /// başlar, worker bir sonraki gece yarısında gerçek açılışı yazınca düzelir).
  final double? openBuying;
  final double? openSelling;

  const TruncgilQuote({
    required this.buying,
    required this.selling,
    this.openBuying,
    this.openSelling,
  });
}
