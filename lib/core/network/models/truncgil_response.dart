import 'truncgil_quote.dart';

class TruncgilMeta {
  final DateTime updateDate;

  /// Sunucunun bildirdiği, desteklenen en düşük uygulama sürümü (ör. "1.2.0").
  /// Worker yanıta bu alanı eklerse (henüz eklemeyebilir) zorunlu-güncelleme
  /// kapısı bunu kullanır; null ise güncelleme zorlanmaz (bkz. UpdateService).
  final String? minAppVersion;

  /// Kaynağın (altinapi) KENDİ bildirdiği "verim eski" bayrağı — worker'ın
  /// eklediği bir şey değil, upstream yanıtından aynen geçiyor. true ise
  /// altinapi'nin kendi beslemesi donmuş demektir; [PriceRepository] bunu
  /// yerel eskime hesabından bağımsız bir ek sinyal olarak kullanır.
  final bool sourceStale;

  const TruncgilMeta({
    required this.updateDate,
    this.minAppVersion,
    this.sourceStale = false,
  });
}

class TruncgilResponse {
  final TruncgilMeta meta;

  /// Anahtar: uygulama içi eski (Truncgil'den kalma) API key (ör. "GRA",
  /// "USD"). Değer: fiyat verisi. bkz. asset_id_map.dart.
  final Map<String, TruncgilQuote> rates;

  const TruncgilResponse({required this.meta, required this.rates});
}
