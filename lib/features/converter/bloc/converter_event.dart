part of 'converter_bloc.dart';

sealed class ConverterEvent extends Equatable {
  const ConverterEvent();

  @override
  List<Object?> get props => [];
}

/// Asset'leri yükle ve fiyat stream'ine abone ol.
final class ConverterSubscriptionRequested extends ConverterEvent {
  const ConverterSubscriptionRequested();
}

/// Kaynak (FROM) asset değişti.
final class ConverterFromAssetChanged extends ConverterEvent {
  final String assetId;

  const ConverterFromAssetChanged({required this.assetId});

  @override
  List<Object?> get props => [assetId];
}

/// Hedef (TO) asset değişti.
final class ConverterToAssetChanged extends ConverterEvent {
  final String assetId;

  const ConverterToAssetChanged({required this.assetId});

  @override
  List<Object?> get props => [assetId];
}

/// Kullanıcı miktar girdi — ham metin (parse hatası olabilir).
final class ConverterAmountChanged extends ConverterEvent {
  final String rawInput;

  const ConverterAmountChanged({required this.rawInput});

  @override
  List<Object?> get props => [rawInput];
}

/// Kaynak/hedef yer değiştir (rawInput korunur).
final class ConverterSwapped extends ConverterEvent {
  const ConverterSwapped();
}

/// Fiyat stream'i güncellendi — internal köprü.
final class _ConverterPricesUpdated extends ConverterEvent {
  const _ConverterPricesUpdated();
}

/// Fiyat stream'i hata verdi — internal.
final class _ConverterFailed extends ConverterEvent {
  final String message;

  const _ConverterFailed(this.message);

  @override
  List<Object?> get props => [message];
}
