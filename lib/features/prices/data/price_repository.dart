import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../core/database/database.dart';
import '../../../core/network/asset_id_map.dart';
import '../../../core/network/models/truncgil_exception.dart';
import '../../../core/network/truncgil_api_client.dart';
import '../../../shared/mock/price_direction.dart';
import 'models/price_with_status.dart';
import 'models/refresh_result.dart';

/// Bir troy ons = 31.1035 gram — ONS altını gram fiyatından türetilirken.
const _kGramsPerOunce = 31.1035;

/// DB ile API arasındaki stale-while-revalidate köprüsü.
///
/// - **DB = kaynak of truth.** UI [watchPrices]'ı dinler; API arka planda
///   [refresh] ile DB'yi besler.
/// - **Offline-first.** [refresh] ağ hatasında DB'yi BOZMAZ, hatayı
///   [RefreshFailure] ile bildirir; eski veri stale olarak ekranda kalır.
/// - **Zaman bazlı stale.** [watchPrices] hem DB değişimine hem de zaman
///   geçişine tepki verir: kullanıcı ekranda dururken 2 dakika dolunca,
///   DB'de değişiklik olmasa bile `isStale` true'ya döner.
///
/// BLoC/get_it bağlama Parça 4'te; burada DAO ve ApiClient constructor'dan
/// inject edilir, sınıf tek başına test edilebilir.
class PriceRepository {
  final PriceQuotesDao _dao;
  final TruncgilApiClient _api;

  /// Bu süreden eski veri stale sayılır.
  final Duration staleThreshold;

  /// [watchPrices] stream'inin zaman bazlı yeniden hesaplama periyodu.
  final Duration _stalePollInterval;

  PriceRepository({
    required this._dao,
    required this._api,
    this.staleThreshold = const Duration(minutes: 2),
    this._stalePollInterval = const Duration(seconds: 15),
  });

  StreamController<List<PriceWithStatus>>? _controller;
  StreamSubscription<List<PriceQuote>>? _dbSub;
  Timer? _staleTimer;
  Timer? _autoRefreshTimer;

  /// DB'den gelen son ham veri — stale timer bunun üzerinden yeniden yayınlar.
  List<PriceQuote> _latest = const [];

  bool _isRefreshing = false;

  // ---------------------------------------------------------------------------
  // Okuma
  // ---------------------------------------------------------------------------

  /// Fiyatları tazelik damgasıyla birlikte yayınlar.
  ///
  /// İki tetikleyici birleşir (Rx'siz, native Stream + Timer):
  ///   1. [PriceQuotesDao.watchAll] — DB değiştiğinde
  ///   2. [Timer.periodic] — zaman geçtiğinde (idle stale geçişi)
  Stream<List<PriceWithStatus>> watchPrices() {
    final controller = _controller ??=
        StreamController<List<PriceWithStatus>>.broadcast();
    _ensureWatching();
    return controller.stream;
  }

  void _ensureWatching() {
    _dbSub ??= _dao.watchAll().listen((quotes) {
      _latest = quotes;
      _emit();
    });
    _staleTimer ??= Timer.periodic(_stalePollInterval, (_) => _emit());
  }

  void _emit() {
    final controller = _controller;
    if (controller == null || controller.isClosed) return;
    final now = DateTime.now();
    controller.add([
      for (final q in _latest)
        PriceWithStatus.compute(q, staleThreshold: staleThreshold, now: now),
    ]);
  }

  // ---------------------------------------------------------------------------
  // Yazma / senkronizasyon
  // ---------------------------------------------------------------------------

  /// API'den çeker, uygulama ID'lerine çevirip DB'ye yazar.
  ///
  /// Hata durumunda DB'ye DOKUNMAZ (fetch başarısızsa upsert hiç çalışmaz),
  /// [RefreshFailure] döner. Üst üste çağrılırsa ilki bitene kadar
  /// [RefreshSkipped] döner (spam guard).
  Future<RefreshResult> refresh() async {
    if (_isRefreshing) return const RefreshSkipped();
    _isRefreshing = true;
    try {
      final response = await _api.fetchToday();

      final companions = <PriceQuotesCompanion>[];
      for (final entry in response.rates.entries) {
        final assetId = apiKeyToAssetId[entry.key];
        if (assetId == null) {
          // Mapping'de karşılığı yok (ör. ONS) — crash etme, atla.
          if (kDebugMode) {
            debugPrint(
              'PriceRepository: eşlenmemiş API key atlandı → ${entry.key}',
            );
          }
          continue;
        }
        final q = entry.value;
        companions.add(
          PriceQuotesCompanion.insert(
            assetId: assetId,
            buy: q.buying,
            sell: q.selling,
            changePercent: q.change,
            changeDirection: _directionOf(q.change),
            updatedAt: response.meta.updateDate,
          ),
        );
      }

      // ONS altını API'de 0 geliyor → dolar bazında türet. Ons uluslararası
      // olarak USD ile kote edilir: ons(USD) = gram altın(TL) × 31.1035 / USD/TRY.
      final gra = response.rates['GRA'];
      final usd = response.rates['USD'];
      if (gra != null &&
          usd != null &&
          gra.selling > 0 &&
          usd.buying > 0 &&
          usd.selling > 0) {
        companions.add(
          PriceQuotesCompanion.insert(
            assetId: 'ons',
            buy: gra.buying * _kGramsPerOunce / usd.buying,
            sell: gra.selling * _kGramsPerOunce / usd.selling,
            changePercent: gra.change,
            changeDirection: _directionOf(gra.change),
            updatedAt: response.meta.updateDate,
          ),
        );
      }

      // 22 ayar gram API'de yok (yalnızca 22 ayar bilezik var) → has altından
      // türet: 22 ayar = has × 22/24 (ayar saflık oranı). HAS = GRAMHASALTIN.
      final has = response.rates['HAS'];
      if (has != null && has.selling > 0) {
        const factor = 22 / 24;
        companions.add(
          PriceQuotesCompanion.insert(
            assetId: 'ayar_22',
            buy: has.buying * factor,
            sell: has.selling * factor,
            changePercent: has.change,
            changeDirection: _directionOf(has.change),
            updatedAt: response.meta.updateDate,
          ),
        );
      }

      if (companions.isNotEmpty) {
        await _dao.upsertAll(companions);
      }
      return RefreshSuccess(companions.length);
    } on TruncgilApiException catch (e) {
      // Ağ/parse hatası: DB dokunulmadı, eski veri korunuyor.
      return RefreshFailure(e);
    } finally {
      _isRefreshing = false;
    }
  }

  /// changeDirection'ı changePercent işaretinden türetir (API doğrudan vermez).
  static PriceDirection _directionOf(double change) {
    if (change > 0) return PriceDirection.up;
    if (change < 0) return PriceDirection.down;
    return PriceDirection.flat;
  }

  // ---------------------------------------------------------------------------
  // Yaşam döngüsü
  // ---------------------------------------------------------------------------

  /// Periyodik arka plan tazeleme başlatır. Lifecycle-aware başlatma/durdurma
  /// Parça 4'te (BLoC) yapılır; burada sadece mekanizma kurulur.
  void startAutoRefresh({Duration interval = const Duration(seconds: 15)}) {
    _autoRefreshTimer?.cancel();
    _autoRefreshTimer = Timer.periodic(interval, (_) => refresh());
  }

  void stopAutoRefresh() {
    _autoRefreshTimer?.cancel();
    _autoRefreshTimer = null;
  }

  /// Tüm timer/subscription/controller'ları kapatır — leak bırakmaz.
  Future<void> dispose() async {
    stopAutoRefresh();
    _staleTimer?.cancel();
    _staleTimer = null;
    await _dbSub?.cancel();
    _dbSub = null;
    await _controller?.close();
    _controller = null;
  }
}
