import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/database/database.dart';
import '../../../core/network/connectivity_service.dart';
import '../data/models/price_with_status.dart';
import '../data/models/refresh_result.dart';
import '../data/price_repository.dart';

part 'prices_event.dart';
part 'prices_state.dart';

/// Fiyatlar ekranının BLoC'u — [PriceRepository]'yi tüketir.
///
/// - Abonelik [PricesSubscriptionRequested] ile açılır: stream'e bağlanır +
///   arka plan tazeleme başlar.
/// - DB/stream her güncellendiğinde [PricesLoaded] yenilenir.
/// - Ağ hatası offline-first: DB'de veri varsa sessiz geçilir, yoksa
///   [PricesError].
class PricesBloc extends Bloc<PricesEvent, PricesState> {
  final PriceRepository _repository;
  final AssetsDao _assetsDao;
  final ConnectivityService _connectivity;

  /// Arka plan tazeleme aralığı. 2 sn sabit: altinapi Starter limiti
  /// 30 istek/dk (= 2 sn'de 1) ve worker cache'i de 2 sn — kullanıcıya
  /// seçenek sunulmuyor (Ayarlar sayfası kaldırıldı), testler kendi
  /// değerini geçebilir.
  final Duration _refreshInterval;

  /// Bağlantı düşünce şeridi göstermeden önce beklenen kısa süre — anlık
  /// kopmalarda (tünel/asansör) titremeyi engeller.
  static const _offlineDebounce = Duration(seconds: 2);

  StreamSubscription<List<PriceWithStatus>>? _pricesSub;
  StreamSubscription<bool>? _connSub;
  StreamSubscription<RefreshResult>? _outcomeSub;
  Timer? _offlineTimer;

  /// Varlık metadata'sı — bir kez yüklenir, her PricesLoaded'a taşınır.
  List<Asset> _assets = const [];

  PricesBloc(
    this._repository,
    this._assetsDao, {
    this._connectivity = const AlwaysOnlineConnectivity(),
    this._refreshInterval = const Duration(seconds: 2),
  }) : super(const PricesInitial()) {
    on<PricesSubscriptionRequested>(_onSubscriptionRequested);
    on<PricesRefreshRequested>(_onRefreshRequested);
    on<PricesFavoriteToggled>(_onFavoriteToggled);
    on<_PricesUpdated>(_onUpdated);
    on<_PricesConnectivityChanged>(_onConnectivityChanged);
    on<_PricesOfflineConfirmed>(_onOfflineConfirmed);
    on<_PricesAutoOutcome>(_onAutoOutcome);
  }

  Future<void> _onFavoriteToggled(
    PricesFavoriteToggled event,
    Emitter<PricesState> emit,
  ) async {
    final idx = _assets.indexWhere((a) => a.id == event.assetId);
    if (idx == -1) return;
    await _assetsDao.setFavorite(event.assetId, !_assets[idx].isFavorite);
    // Yeniden oku — hem güncel isFavorite hem yeni sıralama (favoriler üstte).
    _assets = await _assetsDao.getAll();
    final s = state;
    if (s is PricesLoaded) emit(s.copyWith(assets: _assets));
  }

  Future<void> _onSubscriptionRequested(
    PricesSubscriptionRequested event,
    Emitter<PricesState> emit,
  ) async {
    emit(const PricesLoading());
    _assets = await _assetsDao.getAll();
    _repository.startAutoRefresh(interval: _refreshInterval);
    await _pricesSub?.cancel();
    _pricesSub = _repository.watchPrices().listen(
      (prices) => add(_PricesUpdated(prices)),
    );
    // Ağ arayüzü değişimini dinle — bağlantı kesilir kesilmez (2 dk eskime
    // sayacını beklemeden) offline şeridini gösterebilmek için.
    await _connSub?.cancel();
    _connSub = _connectivity.onStatusChanged.listen(
      (online) => add(_PricesConnectivityChanged(online)),
    );
    // Arka plan tazeleme sonuçlarını dinle — kullanıcı bir şey yapmadan
    // "kaynak erişilemez / internet yok / sağlıklı" geçişlerinin şeride
    // yansıması için.
    await _outcomeSub?.cancel();
    _outcomeSub = _repository.refreshOutcomes.listen(
      (result) => add(_PricesAutoOutcome(result)),
    );
    // Soğuk açılışta hemen bir tazeleme tetikle: DB doluysa stream veriyi
    // getirir; boş + bağlantı yoksa bu refresh ConnectionFailure'ı yüzeye
    // çıkarır (aksi halde ilk auto-refresh tick'ine kadar boş beklerdik).
    add(const PricesRefreshRequested());
  }

  /// Ağ arayüzü değişti. Düştüyse kısa bir debounce sonrası şeridi göster;
  /// geri geldiyse hemen tazele (gerçekten erişilebilir mi refresh sonucu
  /// belirler — captive portal'da isOffline true kalır).
  void _onConnectivityChanged(
    _PricesConnectivityChanged event,
    Emitter<PricesState> emit,
  ) {
    _offlineTimer?.cancel();
    if (event.online) {
      add(const PricesRefreshRequested());
    } else {
      _offlineTimer = Timer(_offlineDebounce, () {
        if (!isClosed) add(const _PricesOfflineConfirmed());
      });
    }
  }

  void _onOfflineConfirmed(
    _PricesOfflineConfirmed event,
    Emitter<PricesState> emit,
  ) {
    final s = state;
    if (s is PricesLoaded) {
      emit(s.copyWith(connection: PricesConnection.offline));
    }
  }

  /// Arka plan tazelemesinin sonucu — yalnızca gösterilen bir liste varken
  /// bağlantı/kaynak şeridini günceller (sessiz; isRefreshing'e dokunmaz).
  /// Boş/soğuk-açılış durumlarını bloc-driven refresh yönetir.
  void _onAutoOutcome(_PricesAutoOutcome event, Emitter<PricesState> emit) {
    final s = state;
    if (s is! PricesLoaded) return;
    switch (event.result) {
      case RefreshSuccess():
        _offlineTimer?.cancel();
        emit(s.copyWith(connection: PricesConnection.ok));
      case RefreshNoConnection():
        emit(s.copyWith(connection: PricesConnection.offline));
      case RefreshFailure():
        emit(s.copyWith(connection: PricesConnection.sourceUnavailable));
      // Atlandı: bağlantı durumu hakkında bir şey söylemez.
      case RefreshSkipped():
        break;
    }
  }

  void _onUpdated(_PricesUpdated event, Emitter<PricesState> emit) {
    final s = state;
    // isRefreshing'e dokunma — onu refresh handler yönetir.
    if (s is PricesLoaded) {
      emit(s.copyWith(prices: event.prices));
    } else {
      emit(PricesLoaded(prices: event.prices, assets: _assets));
    }
  }

  Future<void> _onRefreshRequested(
    PricesRefreshRequested event,
    Emitter<PricesState> emit,
  ) async {
    final s = state;
    if (s is PricesLoaded) {
      emit(s.copyWith(isRefreshing: true));
    }

    final result = await _repository.refresh();
    final cur = state;
    switch (result) {
      // Başarı: bağlantı ve kaynak sağlıklı → şeridi temizle.
      case RefreshSuccess():
        _offlineTimer?.cancel();
        if (cur is PricesLoaded) {
          emit(
            cur.copyWith(isRefreshing: false, connection: PricesConnection.ok),
          );
        }
      // Atlandı (in-flight refresh vardı): bağlantı durumu hakkında bir şey
      // söylemez, connection'a dokunma.
      case RefreshSkipped():
        if (cur is PricesLoaded) emit(cur.copyWith(isRefreshing: false));
      // İnternet yok: DB'de veri varsa offline-first (fiyat korunur) + offline
      // şeridi; hiç veri yoksa tam ekran "Bağlantı Yok".
      case RefreshNoConnection():
        if (cur is PricesLoaded) {
          emit(
            cur.copyWith(
              isRefreshing: false,
              connection: PricesConnection.offline,
            ),
          );
        } else {
          emit(const ConnectionFailure());
        }
      // Sunucu/parse hatası (bağlantı VAR): internet sorunu DEĞİL, fiyat kaynağı
      // erişilemez. DB'de veri varsa "kaynak erişilemez" şeridi; yoksa genel
      // sunucu hatası ekranı (kullanıcı kendi bağlantısını suçlamasın).
      case RefreshFailure():
        if (cur is PricesLoaded) {
          emit(
            cur.copyWith(
              isRefreshing: false,
              connection: PricesConnection.sourceUnavailable,
            ),
          );
        } else {
          emit(const PricesError(message: AppStrings.pricesErrorSourceBody));
        }
    }
  }

  @override
  Future<void> close() async {
    _offlineTimer?.cancel();
    await _connSub?.cancel();
    await _outcomeSub?.cancel();
    await _pricesSub?.cancel();
    _repository.stopAutoRefresh();
    return super.close();
  }
}
