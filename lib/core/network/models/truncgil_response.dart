import 'truncgil_quote.dart';

class TruncgilMeta {
  final DateTime updateDate;

  /// Negatif değer = verinin ne kadar önce güncellendiği (dakika).
  /// Örn. -0.83 ≈ 50 saniye önce.
  final double minutesAgo;

  const TruncgilMeta({required this.updateDate, required this.minutesAgo});

  factory TruncgilMeta.fromJson(Map<String, dynamic> json) {
    DateTime? parsed;
    try {
      final raw = json['Update_Date'] as String?;
      // Format: "2026-06-30 17:29:04" — Dart parse eder, değiştirme gerekmiyor.
      if (raw != null) parsed = DateTime.parse(raw);
    } catch (_) {}
    return TruncgilMeta(
      updateDate: parsed ?? DateTime.now(),
      minutesAgo: (json['Minutes_Ago'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class TruncgilResponse {
  final TruncgilMeta meta;

  /// Anahtar: API key (ör. "GRA", "USD"). Değer: fiyat verisi.
  final Map<String, TruncgilQuote> rates;

  const TruncgilResponse({required this.meta, required this.rates});

  factory TruncgilResponse.fromJson(Map<String, dynamic> json) {
    final metaRaw = json['Meta_Data'];
    final meta = metaRaw is Map<String, dynamic>
        ? TruncgilMeta.fromJson(metaRaw)
        : TruncgilMeta(updateDate: DateTime.now(), minutesAgo: 0);

    final rawRates = json['Rates'];
    final rates = <String, TruncgilQuote>{};
    if (rawRates is Map<String, dynamic>) {
      for (final entry in rawRates.entries) {
        if (entry.value is Map<String, dynamic>) {
          rates[entry.key] = TruncgilQuote.fromJson(
            entry.value as Map<String, dynamic>,
          );
        }
      }
    }

    return TruncgilResponse(meta: meta, rates: rates);
  }
}
