part of 'prices_bloc.dart';

sealed class PricesState extends Equatable {
  const PricesState();

  @override
  List<Object?> get props => [];
}

/// Başlangıç — henüz abonelik açılmadı.
final class PricesInitial extends PricesState {
  const PricesInitial();
}

/// İlk veri bekleniyor (DB boş, API henüz gelmedi).
final class PricesLoading extends PricesState {
  const PricesLoading();
}

/// Gösterilecek fiyatlar hazır.
final class PricesLoaded extends PricesState {
  final List<PriceWithStatus> prices;

  /// Varlık metadata'sı (isim, kategori, unit) — sortOrder'a göre sıralı.
  /// Bir kez yüklenir, stream güncellemelerinde korunur.
  final List<Asset> assets;

  /// Pull-to-refresh sırasında true — mevcut liste gizlenmez, sadece
  /// ince bir gösterge için kullanılır.
  final bool isRefreshing;

  const PricesLoaded({
    required this.prices,
    required this.assets,
    this.isRefreshing = false,
  });

  PricesLoaded copyWith({
    List<PriceWithStatus>? prices,
    List<Asset>? assets,
    bool? isRefreshing,
  }) =>
      PricesLoaded(
        prices: prices ?? this.prices,
        assets: assets ?? this.assets,
        isRefreshing: isRefreshing ?? this.isRefreshing,
      );

  @override
  List<Object?> get props => [prices, assets, isRefreshing];
}

/// Network hatası geldi VE DB'de gösterecek veri yok.
final class PricesError extends PricesState {
  final String message;

  const PricesError({required this.message});

  @override
  List<Object?> get props => [message];
}
