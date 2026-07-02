part of 'prices_bloc.dart';

sealed class PricesEvent extends Equatable {
  const PricesEvent();

  @override
  List<Object?> get props => [];
}

/// İlk açılış: repository stream'ine abone ol + autoRefresh başlat.
final class PricesSubscriptionRequested extends PricesEvent {
  const PricesSubscriptionRequested();
}

/// Kullanıcı pull-to-refresh yaptı: manuel refresh tetikle.
final class PricesRefreshRequested extends PricesEvent {
  const PricesRefreshRequested();
}

/// Bir varlığın favori durumunu değiştir (uzun basma). Kalıcı; liste yeniden
/// sıralanır (favoriler üste).
final class PricesFavoriteToggled extends PricesEvent {
  final String assetId;

  const PricesFavoriteToggled(this.assetId);

  @override
  List<Object?> get props => [assetId];
}

/// Repository stream'inden yeni veri geldi — internal köprü (private).
final class _PricesUpdated extends PricesEvent {
  final List<PriceWithStatus> prices;

  const _PricesUpdated(this.prices);

  @override
  List<Object?> get props => [prices];
}
