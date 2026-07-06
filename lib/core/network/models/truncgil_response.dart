import 'truncgil_quote.dart';

class TruncgilMeta {
  final DateTime updateDate;

  const TruncgilMeta({required this.updateDate});
}

class TruncgilResponse {
  final TruncgilMeta meta;

  /// Anahtar: uygulama içi eski (Truncgil'den kalma) API key (ör. "GRA",
  /// "USD"). Değer: fiyat verisi. bkz. asset_id_map.dart.
  final Map<String, TruncgilQuote> rates;

  const TruncgilResponse({required this.meta, required this.rates});
}
