import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/database/database.dart';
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

  /// Arka plan tazeleme aralığı — açılışta ayarlardan gelir (kalıcı seçim
  /// soğuk açılışta da uygulansın). Oturum içi değişimi SettingsPage doğrudan
  /// repository.startAutoRefresh ile canlı yapar.
  final Duration _refreshInterval;

  StreamSubscription<List<PriceWithStatus>>? _pricesSub;

  /// Varlık metadata'sı — bir kez yüklenir, her PricesLoaded'a taşınır.
  List<Asset> _assets = const [];

  PricesBloc(
    this._repository,
    this._assetsDao, {
    this._refreshInterval = const Duration(seconds: 15),
  }) : super(const PricesInitial()) {
    on<PricesSubscriptionRequested>(_onSubscriptionRequested);
    on<PricesRefreshRequested>(_onRefreshRequested);
    on<PricesFavoriteToggled>(_onFavoriteToggled);
    on<_PricesUpdated>(_onUpdated);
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
      // Başarı/atlanma: stream yeni veriyi zaten getirecek, sadece göstergeyi in.
      case RefreshSuccess() || RefreshSkipped():
        if (cur is PricesLoaded) emit(cur.copyWith(isRefreshing: false));
      // Hata: DB'de veri varsa sessiz fail (offline-first), yoksa hata göster.
      case RefreshFailure(:final error):
        if (cur is PricesLoaded) {
          emit(cur.copyWith(isRefreshing: false));
        } else {
          emit(PricesError(message: error.message));
        }
    }
  }

  @override
  Future<void> close() async {
    await _pricesSub?.cancel();
    _repository.stopAutoRefresh();
    return super.close();
  }
}
