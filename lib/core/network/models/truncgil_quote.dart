class TruncgilQuote {
  final double buying;
  final double selling;

  /// Yüzde değişim — negatif olabilir (örn. -0.66 = %0,66 düşüş).
  final double change;
  final String type;

  /// [change] güvenilir (kaynak günlük değişim veriyor) mu? false ise
  /// PriceRepository [change]'i 0 kabul eder ve UI % rozetini gizler —
  /// bazı kaynaklar (altinapi) günlük değişim vermez, bunu uydurmak yerine
  /// dürüstçe gizlemek tercih edildi.
  final bool changeAvailable;

  const TruncgilQuote({
    required this.buying,
    required this.selling,
    required this.change,
    required this.type,
    this.changeAvailable = true,
  });

  factory TruncgilQuote.fromJson(Map<String, dynamic> json) => TruncgilQuote(
    buying: (json['Buying'] as num?)?.toDouble() ?? 0.0,
    selling: (json['Selling'] as num?)?.toDouble() ?? 0.0,
    change: (json['Change'] as num?)?.toDouble() ?? 0.0,
    type: (json['Type'] as String?) ?? '',
  );
}
