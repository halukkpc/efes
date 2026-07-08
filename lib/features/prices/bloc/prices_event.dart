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

/// Ağ arayüzü durumu değişti (connectivity_plus) — internal köprü (private).
/// [online] false → bağlantı düştü; true → arayüz geri geldi (tazeleyip doğrula).
final class _PricesConnectivityChanged extends PricesEvent {
  final bool online;

  const _PricesConnectivityChanged(this.online);

  @override
  List<Object?> get props => [online];
}

/// Bağlantı kısa süreli değil, gerçekten düştü (debounce sonrası doğrulandı) —
/// internal köprü (private). Anlık kopmalarda şerit titremesin diye araya konur.
final class _PricesOfflineConfirmed extends PricesEvent {
  const _PricesOfflineConfirmed();
}

/// Arka plan (auto-refresh) tazelemesinin sonucu geldi — internal köprü
/// (private). Kullanıcı hiçbir şey yapmadan, "internet yok" ↔ "kaynak
/// erişilemez" ↔ "sağlıklı" geçişlerinin şeride yansıması için. isRefreshing'e
/// dokunmaz (sessiz arka plan).
final class _PricesAutoOutcome extends PricesEvent {
  final RefreshResult result;

  const _PricesAutoOutcome(this.result);

  @override
  List<Object?> get props => [result];
}
