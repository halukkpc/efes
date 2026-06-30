class TruncgilQuote {
  final double buying;
  final double selling;

  /// Yüzde değişim — negatif olabilir (örn. -0.66 = %0,66 düşüş).
  final double change;
  final String type;

  const TruncgilQuote({
    required this.buying,
    required this.selling,
    required this.change,
    required this.type,
  });

  factory TruncgilQuote.fromJson(Map<String, dynamic> json) => TruncgilQuote(
    buying: (json['Buying'] as num?)?.toDouble() ?? 0.0,
    selling: (json['Selling'] as num?)?.toDouble() ?? 0.0,
    change: (json['Change'] as num?)?.toDouble() ?? 0.0,
    type: (json['Type'] as String?) ?? '',
  );
}
