part of 'prices_bloc.dart';

/// [PricesLoaded]'daki bağlantı/kaynak sağlığı — üstteki uyarı şeridini ve
/// fiyatların soluklaştırılmasını belirler. Eskime (isStale) bundan bağımsız,
/// fiyatların yaşından türetilir.
enum PricesConnection {
  /// Bağlantı ve fiyat kaynağı sağlıklı.
  ok,

  /// Cihazda internet yok (offline).
  offline,

  /// İnternet var ama fiyat kaynağına (worker/altinapi) ulaşılamıyor.
  sourceUnavailable,
}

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

  /// Bağlantı/kaynak sağlığı. [PricesConnection.ok] dışındaki durumlarda mevcut
  /// fiyatlar gösterilmeye devam eder (offline-first) ama UI belirgin bir uyarı
  /// şeridi çizer ve fiyatları soluklaştırır. Eskime (isStale) sayacından
  /// bağımsız: sorun oluşur oluşmaz güncellenir, 2 dakika beklenmez.
  final PricesConnection connection;

  const PricesLoaded({
    required this.prices,
    required this.assets,
    this.isRefreshing = false,
    this.connection = PricesConnection.ok,
  });

  PricesLoaded copyWith({
    List<PriceWithStatus>? prices,
    List<Asset>? assets,
    bool? isRefreshing,
    PricesConnection? connection,
  }) => PricesLoaded(
    prices: prices ?? this.prices,
    assets: assets ?? this.assets,
    isRefreshing: isRefreshing ?? this.isRefreshing,
    connection: connection ?? this.connection,
  );

  @override
  List<Object?> get props => [prices, assets, isRefreshing, connection];
}

/// Network hatası geldi VE DB'de gösterecek veri yok.
final class PricesError extends PricesState {
  final String message;

  const PricesError({required this.message});

  @override
  List<Object?> get props => [message];
}

/// İnternet bağlantısı yok VE DB'de gösterecek veri yok.
///
/// [PricesError]'dan ayrı tutulur: UI bu durumda genel hata yerine özel bir
/// "Bağlantı Yok" ekranı (NoConnectionView) gösterir. DB'de veri varsa bu state
/// hiç emit edilmez — offline-first gereği stale veri [PricesLoaded] olarak
/// ekranda kalır.
final class ConnectionFailure extends PricesState {
  const ConnectionFailure();
}
