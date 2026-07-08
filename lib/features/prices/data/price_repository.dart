import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/foundation.dart';

import '../../../core/database/database.dart';
import '../../../core/network/asset_id_map.dart';
import '../../../core/network/connectivity_service.dart';
import '../../../core/network/models/truncgil_exception.dart';
import '../../../core/network/price_api_client.dart';
import '../../../shared/mock/price_direction.dart';
import 'models/price_with_status.dart';
import 'models/refresh_result.dart';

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
  final PriceApiClient _api;
  final ConnectivityService _connectivity;

  /// Bu süreden eski veri stale sayılır.
  final Duration staleThreshold;

  /// [watchPrices] stream'inin zaman bazlı yeniden hesaplama periyodu.
  final Duration _stalePollInterval;

  PriceRepository({
    required this._dao,
    required this._api,
    ConnectivityService? connectivity,
    this.staleThreshold = const Duration(minutes: 2),
    this._stalePollInterval = const Duration(seconds: 15),
  }) : // Varsayılan: her zaman online kabul (mevcut testler network katmanını
       // zaten sahteliyor). Prod'da get_it gerçek servisi enjekte eder.
       _connectivity = connectivity ?? const AlwaysOnlineConnectivity();

  StreamController<List<PriceWithStatus>>? _controller;
  StreamSubscription<List<PriceQuote>>? _dbSub;
  Timer? _staleTimer;
  Timer? _autoRefreshTimer;

  /// Arka plan (auto-refresh) tazelemelerinin sonucu buradan yayınlanır.
  /// Manuel/ilk tazeleme sonucu doğrudan [refresh]'in dönüşüyle taşınır; bu
  /// akış YALNIZCA arka plan tick'leri içindir — böylece kullanıcı bir şey
  /// yapmadan "internet yok / kaynak erişilemez / sağlıklı" geçişleri UI'a
  /// düşer. Çift işlenmeyi önlemek için [refresh]'in kendisi buraya yazmaz.
  StreamController<RefreshResult>? _outcomeController;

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
  /// altinapi günlük % değişim vermediğinden (yalnızca anlık alış/satış)
  /// bunu **worker'ın verdiği günün açılış fiyatına göre** hesaplarız
  /// ([TruncgilQuote.openSelling] — worker her gece yarısı İstanbul saatiyle
  /// bu referansı Cloudflare KV'ye kaydedip yanıta ekliyor, bkz.
  /// altinapi_client.dart). Worker henüz bir açılış vermemişse (ör. servis
  /// yeni kuruldu) o anki fiyat üzerinden % değişim 0 çıkar — kalıcı bir
  /// durum değil, worker gece yarısı gerçek açılışı yazınca düzelir.
  ///
  /// Hata durumunda DB'ye DOKUNMAZ (fetch başarısızsa upsert hiç çalışmaz),
  /// [RefreshFailure] döner. Üst üste çağrılırsa ilki bitene kadar
  /// [RefreshSkipped] döner (spam guard).
  Future<RefreshResult> refresh() async {
    if (_isRefreshing) return const RefreshSkipped();
    _isRefreshing = true;
    try {
      // İstek öncesi bağlantı yoksa doomed isteği hiç yapma; DB'ye dokunmadan
      // "bağlantı yok" bildir (offline-first: eski veri korunur).
      if (!await _connectivity.hasConnection()) {
        return const RefreshNoConnection();
      }

      final response = await _api.fetchToday();

      // assetId üzerinden dolaşılır (rates üzerinden değil): birden fazla
      // assetId aynı API anahtarını paylaşabilir (ör. HAS + 1gr24k, ikisi
      // de HAS'tan beslenir) — bu, apiKeyToAssetId'nin tersten (1:1) haritası
      // ile ifade edilemez, o yüzden kaynak harita [assetIdToApiKey] kullanılır.
      final companions = <PriceQuotesCompanion>[];
      for (final entry in assetIdToApiKey.entries) {
        final q = response.rates[entry.value];
        if (q == null) {
          // API bu anahtarı vermedi — crash etme, atla.
          if (kDebugMode) {
            debugPrint(
              'PriceRepository: ${entry.key} için veri gelmedi (key: ${entry.value})',
            );
          }
          continue;
        }

        final openSell = q.openSelling ?? q.selling;
        final changePercent = openSell > 0
            ? (q.selling - openSell) / openSell * 100
            : 0.0;

        companions.add(
          PriceQuotesCompanion.insert(
            assetId: entry.key,
            buy: q.buying,
            sell: q.selling,
            changePercent: changePercent,
            changeDirection: _directionOf(changePercent),
            updatedAt: response.meta.updateDate,
            source: const Value('altinapi'),
          ),
        );
      }

      if (companions.isNotEmpty) {
        await _dao.upsertAll(companions);
      }
      return RefreshSuccess(companions.length);
    } on TruncgilApiException catch (e) {
      // Ağ/parse hatası: DB dokunulmadı, eski veri korunuyor. İstek sırasında
      // bağlantı düştüyse bunu "gerçek sunucu hatası"ndan ayır — böylece UI
      // uygun geri bildirimi (Bağlantı Yok ekranı) gösterebilir.
      if (!await _connectivity.hasConnection()) {
        return const RefreshNoConnection();
      }
      return RefreshFailure(e);
    } finally {
      _isRefreshing = false;
    }
  }

  /// changeDirection'ı changePercent işaretinden türetir.
  static PriceDirection _directionOf(double change) {
    if (change > 0) return PriceDirection.up;
    if (change < 0) return PriceDirection.down;
    return PriceDirection.flat;
  }

  // ---------------------------------------------------------------------------
  // Yaşam döngüsü
  // ---------------------------------------------------------------------------

  /// Arka plan tazeleme sonuçları — yalnızca auto-refresh tick'leri (manuel
  /// [refresh] değil). BLoC bunu dinleyip bağlantı/kaynak şeridini günceller.
  Stream<RefreshResult> get refreshOutcomes =>
      (_outcomeController ??= StreamController<RefreshResult>.broadcast())
          .stream;

  /// Periyodik arka plan tazeleme başlatır. Lifecycle-aware başlatma/durdurma
  /// Parça 4'te (BLoC) yapılır; burada sadece mekanizma kurulur.
  void startAutoRefresh({Duration interval = const Duration(seconds: 15)}) {
    _autoRefreshTimer?.cancel();
    _autoRefreshTimer = Timer.periodic(interval, (_) async {
      final result = await refresh();
      final c = _outcomeController;
      if (c != null && !c.isClosed) c.add(result);
    });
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
    await _outcomeController?.close();
    _outcomeController = null;
  }
}
