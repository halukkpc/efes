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

  /// Kaynağın (altinapi ← Harem) bildirdiği kapanış referansı. Harem'in kendi
  /// ekranındaki "Fark" sütunu birebir bu değere göre hesaplanıyor (canlı
  /// karşılaştırmayla doğrulandı) — uygulama Harem'le aynı yüzdeyi göstermek
  /// için farkı öncelikle buna göre hesaplar. DİKKAT: kimi kalemlerde bu değer
  /// bayat/bozuk geliyor (haftalar öncesinden kalma) — PriceRepository bu
  /// yüzden kullanmadan önce [openSelling] ile tutarlılığını doğrular. Bazı
  /// kalemlerde (Gümüş, Ons) hiç gelmez; her iki durumda da [openSelling]'e
  /// düşülür.
  final double? close;

  const TruncgilQuote({
    required this.buying,
    required this.selling,
    this.openBuying,
    this.openSelling,
    this.close,
  });
}
