// PriceRepository testi — in-memory Drift + sahte (deterministik) API.
// Gerçek network'e GİTMEZ; sabit TruncgilResponse objeleri kullanılır.
// flutter test test/price_repository_test.dart

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:efes/core/database/database.dart';
import 'package:efes/core/network/connectivity_service.dart';
import 'package:efes/core/network/models/truncgil_exception.dart';
import 'package:efes/core/network/models/truncgil_quote.dart';
import 'package:efes/core/network/models/truncgil_response.dart';
import 'package:efes/core/network/price_api_client.dart';
import 'package:efes/features/prices/data/models/price_with_status.dart';
import 'package:efes/features/prices/data/models/refresh_result.dart';
import 'package:efes/features/prices/data/price_repository.dart';
import 'package:efes/shared/mock/price_direction.dart';

/// fetchToday()'i override eden sahte client — network yok, deterministik.
class _FakeApi implements PriceApiClient {
  TruncgilResponse? next;
  Object? errorToThrow;
  Duration delay = Duration.zero;
  int fetchCount = 0;

  @override
  Future<TruncgilResponse> fetchToday() async {
    fetchCount++;
    if (delay > Duration.zero) await Future<void>.delayed(delay);
    final err = errorToThrow;
    if (err != null) throw err;
    return next!;
  }
}

/// Bağlantı durumunu test içinden kontrol edilebilir kılan sahte servis.
class _FakeConnectivity implements ConnectivityService {
  bool online;
  int calls = 0;
  _FakeConnectivity({this.online = true});

  @override
  Future<bool> hasConnection() async {
    calls++;
    return online;
  }

  @override
  Stream<bool> get onStatusChanged => const Stream<bool>.empty();
}

TruncgilResponse _response({
  required DateTime updateDate,
  required Map<String, TruncgilQuote> rates,
  bool sourceStale = false,
}) => TruncgilResponse(
  meta: TruncgilMeta(updateDate: updateDate, sourceStale: sourceStale),
  rates: rates,
);

/// [close] verilirse fark ona göre hesaplanır (Harem uyumu). [openSell]
/// verilmezse açılış yok kabul edilir (worker henüz göndermemiş gibi) —
/// PriceRepository bu durumda o anki fiyatı geçici açılış sayar.
TruncgilQuote _quote(
  double buy,
  double sell, {
  double? openSell,
  double? close,
}) => TruncgilQuote(
  buying: buy,
  selling: sell,
  openSelling: openSell,
  close: close,
);

void main() {
  late AppDatabase db;
  late _FakeApi api;
  late PriceRepository repo;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    await db.assetsDao.seedIfEmpty(kSeedAssets); // FK için varlıklar hazır
    api = _FakeApi();
    api.next = _response(
      updateDate: DateTime.now(),
      rates: {
        'HAS': _quote(6200.0, 6210.0), // has_altin + ayar_24
        'CEYREKALTIN': _quote(6200.0, 6210.0),
        'YARIMALTIN': _quote(12000.0, 12010.0),
        'TAMALTIN': _quote(24800.0, 24810.0),
        'AYAR22': _quote(6050.0, 6060.0),
      },
    );
    repo = PriceRepository(
      dao: db.priceQuotesDao,
      api: api,
      // Testlerde stale re-emit'i hızlandır (varsayılan 15sn beklenmez).
      stalePollInterval: const Duration(milliseconds: 40),
    );
  });

  tearDown(() async {
    await repo.dispose();
    await db.close();
  });

  // ---------------------------------------------------------------------------
  // refresh → watchPrices akışı
  // ---------------------------------------------------------------------------

  test('refresh sonrası watchPrices doğru veriyi yansıtır', () async {
    final result = await repo.refresh();
    expect(result, isA<RefreshSuccess>());

    final prices = await repo.watchPrices().firstWhere((l) => l.isNotEmpty);
    final ceyrek = prices.firstWhere((p) => p.assetId == 'ceyrek');
    expect(ceyrek.quote.buy, 6200.0);
    expect(ceyrek.quote.sell, 6210.0);
    // Worker açılış vermedi (openSell null) → o anki fiyat geçici açılış,
    // değişim yok.
    expect(ceyrek.quote.changeDirection, PriceDirection.flat);
    expect(ceyrek.isStale, isFalse);
  });

  test(
    'kaynak close verdiyse fark ona göre hesaplanır (Harem uyumu)',
    () async {
      api.next = _response(
        updateDate: DateTime.now(),
        rates: {
          // close ≠ openSell ama açılışla tutarlı (sapma %1,6 < %3):
          // close öncelikli olmalı.
          'CEYREKALTIN': _quote(
            6250.0,
            6260.0,
            openSell: 6200.0,
            close: 6100.0,
          ),
        },
      );
      await repo.refresh();

      final prices = await repo.watchPrices().firstWhere((l) => l.isNotEmpty);
      final ceyrek = prices.first;
      expect(ceyrek.quote.changeDirection, PriceDirection.up);
      // (6260 - 6100) / 6100 * 100 — openSell (6200) DEĞİL, close esas alınır.
      expect(ceyrek.quote.changePercent, closeTo(2.623, 0.01));
    },
  );

  test(
    'bayat close (açılıştan >%3 sapan) reddedilir, açılışa düşülür',
    () async {
      api.next = _response(
        updateDate: DateTime.now(),
        rates: {
          // Canlı veride görülen bozukluk: Çeyrek'in kapanışı (12053) açılıştan
          // (10215) %18 sapıyor — close ile hesap −%15,5 gibi imkânsız bir
          // günlük fark üretirdi. Filtre bunu reddedip açılışı kullanmalı.
          'CEYREKALTIN': _quote(
            10091.0,
            10188.0,
            openSell: 10215.0,
            close: 12053.0,
          ),
        },
      );
      await repo.refresh();

      final prices = await repo.watchPrices().firstWhere((l) => l.isNotEmpty);
      final ceyrek = prices.first;
      // (10188 - 10215) / 10215 * 100 ≈ -0.264 — close (−15.5) DEĞİL.
      expect(ceyrek.quote.changePercent, closeTo(-0.264, 0.01));
      expect(ceyrek.quote.changeDirection, PriceDirection.down);
    },
  );

  test('close yoksa worker açılışına göre % değişim hesaplanır', () async {
    api.next = _response(
      updateDate: DateTime.now(),
      rates: {'CEYREKALTIN': _quote(6250.0, 6260.0, openSell: 6200.0)},
    );
    await repo.refresh();

    final prices = await repo.watchPrices().firstWhere((l) => l.isNotEmpty);
    final ceyrek = prices.first;
    expect(ceyrek.quote.changeDirection, PriceDirection.up);
    // (6260 - 6200) / 6200 * 100
    expect(ceyrek.quote.changePercent, closeTo(0.968, 0.01));
  });

  test('changeDirection changePercent işaretinden türetiliyor', () async {
    api.next = _response(
      updateDate: DateTime.now(),
      rates: {
        'CEYREKALTIN': _quote(6300.0, 6310.0, openSell: 6200.0), // up
        'YARIMALTIN': _quote(12000.0, 12010.0, openSell: 12400.0), // down
        'TAMALTIN': _quote(24800.0, 24800.0, openSell: 24800.0), // flat
      },
    );
    await repo.refresh();

    final prices = await repo.watchPrices().firstWhere((l) => l.length == 3);
    PriceDirection dir(String id) =>
        prices.firstWhere((p) => p.assetId == id).quote.changeDirection;
    expect(dir('ceyrek'), PriceDirection.up);
    expect(dir('yarim'), PriceDirection.down);
    expect(dir('tam'), PriceDirection.flat);
  });

  // ---------------------------------------------------------------------------
  // Stale hesaplama
  // ---------------------------------------------------------------------------

  test('2 dakikadan eski updatedAt için isStale=true', () async {
    api.next = _response(
      updateDate: DateTime.now().subtract(const Duration(minutes: 3)),
      rates: {
        'HAS': _quote(6200.0, 6210.0),
        'CEYREKALTIN': _quote(1, 1),
        'YARIMALTIN': _quote(2, 2),
        'TAMALTIN': _quote(3, 3),
        'AYAR22': _quote(4, 4),
      },
    );
    await repo.refresh();
    final prices = await repo.watchPrices().firstWhere((l) => l.isNotEmpty);
    expect(prices.first.isStale, isTrue);
  });

  test('taze updatedAt için isStale=false', () async {
    api.next = _response(
      updateDate: DateTime.now(),
      rates: {
        'HAS': _quote(6200.0, 6210.0),
        'CEYREKALTIN': _quote(1, 1),
        'YARIMALTIN': _quote(2, 2),
        'TAMALTIN': _quote(3, 3),
        'AYAR22': _quote(4, 4),
      },
    );
    await repo.refresh();
    final prices = await repo.watchPrices().firstWhere((l) => l.isNotEmpty);
    expect(prices.first.isStale, isFalse);
  });

  test('kaynak sourceStale=true derse taze updatedAt olsa da isStale=true '
      '(forceStale)', () async {
    api.next = _response(
      updateDate: DateTime.now(), // yaş eşiğin çok altında
      sourceStale: true, // ama kaynak kendi beslemesini eski diyor
      rates: {
        'HAS': _quote(6200.0, 6210.0),
        'CEYREKALTIN': _quote(1, 1),
        'YARIMALTIN': _quote(2, 2),
        'TAMALTIN': _quote(3, 3),
        'AYAR22': _quote(4, 4),
      },
    );
    await repo.refresh();
    final prices = await repo.watchPrices().firstWhere((l) => l.isNotEmpty);
    expect(prices.first.isStale, isTrue);
  });

  test(
    'watchPrices zaman geçişinde yeniden yayınlar (stale timer mekanizması)',
    () async {
      await repo.refresh();
      final emissions = <List<PriceWithStatus>>[];
      final sub = repo.watchPrices().listen(emissions.add);
      // ~3 tick @40ms — DB değişmese de re-emit olmalı.
      await Future<void>.delayed(const Duration(milliseconds: 150));
      await sub.cancel();
      expect(emissions.length, greaterThanOrEqualTo(2));
    },
  );

  // ---------------------------------------------------------------------------
  // Offline-first: hata DB'yi bozmaz
  // ---------------------------------------------------------------------------

  test('API hatası mevcut DB verisini korur (offline-first)', () async {
    // Önce başarılı veri yaz.
    await repo.refresh();
    final initialQuotes = await db.priceQuotesDao.watchAll().first;
    final ceyrekInitial = initialQuotes.firstWhere(
      (q) => q.assetId == 'ceyrek',
    );
    expect(ceyrekInitial.sell, 6210.0);

    // Sonra hata fırlat.
    api.errorToThrow = const TruncgilApiException('İnternet bağlantısı yok');
    final result = await repo.refresh();

    expect(result, isA<RefreshFailure>());
    expect((result as RefreshFailure).error, isA<TruncgilApiException>());

    // DB hâlâ eski veriyi tutuyor — bozulmadı.
    final quotes = await db.priceQuotesDao.watchAll().first;
    final ceyrekAfter = quotes.firstWhere((q) => q.assetId == 'ceyrek');
    expect(ceyrekAfter.sell, 6210.0); // Hâlâ eski değer
  });

  // ---------------------------------------------------------------------------
  // Mapping edge-case
  // ---------------------------------------------------------------------------

  test('mapping karşılığı olmayan key (ONS) crash etmeden atlanır', () async {
    api.next = _response(
      updateDate: DateTime.now(),
      rates: {
        'CEYREKALTIN': _quote(6200.0, 6210.0),
        'ONS': _quote(0, 0), // mapping'de yok
        'UNKNOWN_KEY': _quote(1, 1), // mapping'de yok
      },
    );
    final result = await repo.refresh();
    expect(result, isA<RefreshSuccess>());
    expect(
      (result as RefreshSuccess).updatedCount,
      1,
    ); // sadece CEYREKALTIN yazıldı

    final quotes = await db.priceQuotesDao.watchAll().first;
    expect(quotes.map((q) => q.assetId).toList(), ['ceyrek']);
  });

  // ---------------------------------------------------------------------------
  // refresh spam guard
  // ---------------------------------------------------------------------------

  test('devam eden refresh varken ikinci çağrı RefreshSkipped döner', () async {
    api.delay = const Duration(milliseconds: 80);
    final first = repo.refresh(); // in-flight, _isRefreshing=true (sync set)
    final second = await repo.refresh(); // guard'a takılır
    expect(second, isA<RefreshSkipped>());

    final firstResult = await first;
    expect(firstResult, isA<RefreshSuccess>());
    expect(api.fetchCount, 1); // ikinci çağrı fetchToday'e hiç gitmedi
  });

  // ---------------------------------------------------------------------------
  // Auto-refresh timer yaşam döngüsü
  // ---------------------------------------------------------------------------

  test(
    'startAutoRefresh periyodik refresh tetikler, stopAutoRefresh durdurur',
    () async {
      repo.startAutoRefresh(interval: const Duration(milliseconds: 30));
      await Future<void>.delayed(const Duration(milliseconds: 110));
      final countAfterStart = api.fetchCount;
      expect(countAfterStart, greaterThanOrEqualTo(2));

      repo.stopAutoRefresh();
      await Future<void>.delayed(const Duration(milliseconds: 80));
      expect(api.fetchCount, countAfterStart); // durdu, artmadı
    },
  );

  // ---------------------------------------------------------------------------
  // Bağlantı yok (connectivity)
  // ---------------------------------------------------------------------------

  test(
    'bağlantı yokken istek hiç yapılmaz, RefreshNoConnection döner',
    () async {
      final conn = _FakeConnectivity(online: false);
      final offlineRepo = PriceRepository(
        dao: db.priceQuotesDao,
        api: api,
        connectivity: conn,
      );
      addTearDown(offlineRepo.dispose);

      final result = await offlineRepo.refresh();

      expect(result, isA<RefreshNoConnection>());
      expect(api.fetchCount, 0); // doomed istek hiç yapılmadı
      // DB'ye dokunulmadı.
      final quotes = await db.priceQuotesDao.watchAll().first;
      expect(quotes, isEmpty);
    },
  );

  test('mevcut DB verisi bağlantı yokken korunur (offline-first)', () async {
    // Önce online iken veri yaz.
    final conn = _FakeConnectivity(online: true);
    final repo2 = PriceRepository(
      dao: db.priceQuotesDao,
      api: api,
      connectivity: conn,
    );
    addTearDown(repo2.dispose);
    await repo2.refresh();
    final before = await db.priceQuotesDao.watchAll().first;
    expect(before, isNotEmpty);

    // Sonra bağlantı düşsün.
    conn.online = false;
    final result = await repo2.refresh();

    expect(result, isA<RefreshNoConnection>());
    // Eski veri hâlâ yerinde.
    final after = await db.priceQuotesDao.watchAll().first;
    expect(after.length, before.length);
  });

  test(
    'istek sırasında bağlantı düşerse (exception) RefreshNoConnection döner',
    () async {
      // Arayüz "online" görünüyor ama gerçek istek bağlantı hatasıyla düşüyor;
      // hata anındaki reachability probe offline diyor → NoConnection.
      final conn = _FakeConnectivity(online: true);
      final flakyRepo = PriceRepository(
        dao: db.priceQuotesDao,
        api: api,
        connectivity: conn,
      );
      addTearDown(flakyRepo.dispose);

      api.errorToThrow = const TruncgilApiException('altinapi bağlantı hatası');
      conn.online = false; // probe hata anında offline raporlar

      final result = await flakyRepo.refresh();
      expect(result, isA<RefreshNoConnection>());
    },
  );

  test(
    'bağlantı varken sunucu hatası RefreshFailure döner (NoConnection değil)',
    () async {
      final conn = _FakeConnectivity(online: true);
      final repo2 = PriceRepository(
        dao: db.priceQuotesDao,
        api: api,
        connectivity: conn,
      );
      addTearDown(repo2.dispose);

      api.errorToThrow = const TruncgilApiException('500 sunucu hatası');
      // Bağlantı var (online), yani hata gerçek bir sunucu/parse sorunudur.
      final result = await repo2.refresh();
      expect(result, isA<RefreshFailure>());
    },
  );
}
