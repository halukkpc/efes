import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/database/database.dart';

part 'portfolio_event.dart';
part 'portfolio_state.dart';

/// Portföy ekranının BLoC'u — iki Drift stream'ini (items + prices) Rx olmadan
/// birleştirir.
///
/// Cache + guard pattern: her stream'in son değeri saklanır; **her iki stream'den
/// de en az bir emisyon gelmeden** hesaplama yapılmaz (yarım/boş state çıkmaz).
/// Bloc'lar bağımsız — PricesBloc'a bağımlılık yok, kendi DAO'larını inject alır.
class PortfolioBloc extends Bloc<PortfolioEvent, PortfolioState> {
  final AssetsDao _assetsDao;
  final PortfolioItemsDao _portfolioItemsDao;
  final PriceQuotesDao _priceQuotesDao;

  StreamSubscription<List<PortfolioItem>>? _itemsSub;
  StreamSubscription<List<PriceQuote>>? _pricesSub;

  List<Asset> _assets = const [];
  List<PortfolioItem>? _latestItems; // null = henüz emisyon yok
  List<PriceQuote>? _latestPrices; // null = henüz emisyon yok

  // Named initializing-formal: dış argüman adları alt çizgisiz olur
  // (assetsDao:, portfolioItemsDao:, priceQuotesDao:) — DI/testler böyle çağırır.
  PortfolioBloc({
    required this._assetsDao,
    required this._portfolioItemsDao,
    required this._priceQuotesDao,
  }) : super(const PortfolioInitial()) {
    on<PortfolioSubscriptionRequested>(_onSubscriptionRequested);
    on<_PortfolioDataChanged>(_onDataChanged);
    on<_PortfolioFailed>(_onFailed);
    on<PortfolioItemAdded>(_onItemAdded);
    on<PortfolioItemUpdated>(_onItemUpdated);
    on<PortfolioItemDeleted>(_onItemDeleted);
  }

  Future<void> _onSubscriptionRequested(
    PortfolioSubscriptionRequested event,
    Emitter<PortfolioState> emit,
  ) async {
    emit(const PortfolioLoading());
    try {
      _assets = await _assetsDao.getAll();
    } catch (e) {
      emit(PortfolioError(message: e.toString()));
      return;
    }

    await _itemsSub?.cancel();
    await _pricesSub?.cancel();

    _itemsSub = _portfolioItemsDao.watchAll().listen((items) {
      _latestItems = items;
      add(const _PortfolioDataChanged());
    }, onError: (Object e) => add(_PortfolioFailed(e.toString())));
    _pricesSub = _priceQuotesDao.watchAll().listen((prices) {
      _latestPrices = prices;
      add(const _PortfolioDataChanged());
    }, onError: (Object e) => add(_PortfolioFailed(e.toString())));
  }

  void _onDataChanged(
    _PortfolioDataChanged event,
    Emitter<PortfolioState> emit,
  ) {
    final items = _latestItems;
    final prices = _latestPrices;
    // GUARD: iki stream'den de veri gelmeden hesaplama yapma (yarım state yok).
    if (items == null || prices == null) return;
    emit(_recalculate(items, prices));
  }

  void _onFailed(_PortfolioFailed event, Emitter<PortfolioState> emit) {
    emit(PortfolioError(message: event.message));
  }

  // --- CRUD ---
  // Üçü de yalnızca DB'ye yazar; emit ETMEZ. Drift watchAll() stream'i
  // _PortfolioDataChanged'i tetikler → _recalculate yeni PortfolioLoaded üretir
  // (gereksiz loading-flash yok). Hata: yut + logla, Loaded state korunur
  // (tek bir başarısız yazma için tüm portföy listesini kaybetme).

  Future<void> _onItemAdded(
    PortfolioItemAdded event,
    Emitter<PortfolioState> emit,
  ) async {
    try {
      await _portfolioItemsDao.insertItem(
        PortfolioItemsCompanion.insert(
          assetId: event.assetId,
          amount: event.amount,
          avgCostTry: event.avgCostTry,
          addedAt: DateTime.now(),
        ),
      );
    } catch (e) {
      debugPrint('[PortfolioBloc] insert başarısız: $e');
    }
  }

  Future<void> _onItemUpdated(
    PortfolioItemUpdated event,
    Emitter<PortfolioState> emit,
  ) async {
    try {
      // Kısmi companion: assetId/addedAt absent → dokunulmaz.
      await _portfolioItemsDao.updateItem(
        PortfolioItemsCompanion(
          id: Value(event.id),
          amount: Value(event.amount),
          avgCostTry: Value(event.avgCostTry),
        ),
      );
    } catch (e) {
      debugPrint('[PortfolioBloc] update başarısız: $e');
    }
  }

  Future<void> _onItemDeleted(
    PortfolioItemDeleted event,
    Emitter<PortfolioState> emit,
  ) async {
    try {
      await _portfolioItemsDao.deleteItem(event.id);
    } catch (e) {
      debugPrint('[PortfolioBloc] delete başarısız: $e');
    }
  }

  PortfolioLoaded _recalculate(
    List<PortfolioItem> items,
    List<PriceQuote> prices,
  ) {
    final priceMap = {for (final p in prices) p.assetId: p};

    var totalValue = 0.0;
    var totalCost = 0.0;
    for (final item in items) {
      // Fiyat henüz gelmemişse 0 değerle dahil et — crash etme.
      final sell = priceMap[item.assetId]?.sell ?? 0.0;
      totalValue += item.amount * sell;
      totalCost += item.amount * item.avgCostTry;
    }

    return PortfolioLoaded(
      assets: _assets,
      items: items,
      priceMap: priceMap,
      totalValueTry: totalValue,
      totalCostTry: totalCost,
      // Bu sprintte: toplam kâr/zarar (günlük değişim değil — API kapanış vermiyor).
      todayChangeTry: totalValue - totalCost,
    );
  }

  @override
  Future<void> close() async {
    await _itemsSub?.cancel();
    await _pricesSub?.cancel();
    return super.close();
  }
}
