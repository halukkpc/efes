part of 'converter_bloc.dart';

sealed class ConverterState extends Equatable {
  const ConverterState();

  @override
  List<Object?> get props => [];
}

final class ConverterInitial extends ConverterState {
  const ConverterInitial();
}

final class ConverterLoading extends ConverterState {
  const ConverterLoading();
}

/// Hesaplanmış çeviri. [result] null ise girdi parse edilemiyor ya da gerekli
/// fiyat yok → UI'da "—" gösterilir (hata değil).
final class ConverterLoaded extends ConverterState {
  final List<Asset> assets;
  final Map<String, PriceQuote> priceMap;
  final String fromAssetId;
  final String toAssetId;

  /// TextField'daki ham metin (korunur — Bloc dönüştürmez).
  final String rawInput;

  /// (amount × fromQuote.sell) / toQuote.sell. null = hesaplanamıyor.
  final double? result;

  /// Kullanılan fiyatlardan biri >2dk bayat mı.
  final bool isStale;

  const ConverterLoaded({
    required this.assets,
    required this.priceMap,
    required this.fromAssetId,
    required this.toAssetId,
    required this.rawInput,
    required this.result,
    this.isStale = false,
  });

  @override
  List<Object?> get props => [
    assets,
    priceMap,
    fromAssetId,
    toAssetId,
    rawInput,
    result,
    isStale,
  ];
}

final class ConverterError extends ConverterState {
  final String message;

  const ConverterError({required this.message});

  @override
  List<Object?> get props => [message];
}
