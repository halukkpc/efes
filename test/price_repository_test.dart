// PriceRepository testi — in-memory Drift + sahte (deterministik) API.
// Gerçek network'e GİTMEZ; sabit TruncgilResponse objeleri kullanılır.
// flutter test test/price_repository_test.dart

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:efes/core/database/database.dart';
import 'package:efes/core/network/models/truncgil_exception.dart';
import 'package:efes/core/network/models/truncgil_quote.dart';
import 'package:efes/core/network/models/truncgil_response.dart';
import 'package:efes/core/network/truncgil_api_client.dart';
import 'package:efes/features/prices/data/models/price_with_status.dart';
import 'package:efes/features/prices/data/models/refresh_result.dart';
import 'package:efes/features/prices/data/price_repository.dart';
import 'package:efes/shared/mock/price_direction.dart';

/// fetchToday()'i override eden sahte client — network yok, deterministik.
class _FakeApi extends TruncgilApiClient {
  _FakeApi() : super();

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

TruncgilResponse _response({
  required DateTime updateDate,
  required Map<String, TruncgilQuote> rates,
}) => TruncgilResponse(
  meta: TruncgilMeta(updateDate: updateDate, minutesAgo: 0),
  rates: rates,
);

TruncgilQuote _quote(double buy, double sell, double change) =>
    TruncgilQuote(buying: buy, selling: sell, change: change, type: 'x');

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
      rates: {'USD': _quote(46.5, 46.6, 0.3)},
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
    final usd = prices.firstWhere((p) => p.assetId == 'usd_try');
    expect(usd.quote.buy, 46.5);
    expect(usd.quote.sell, 46.6);
    expect(usd.quote.changeDirection, PriceDirection.up); // change 0.3 > 0
    expect(usd.isStale, isFalse);
  });

  test('changeDirection changePercent işaretinden türetiliyor', () async {
    api.next = _response(
      updateDate: DateTime.now(),
      rates: {
        'USD': _quote(1, 1, 0.5), // up
        'EUR': _quote(1, 1, -0.4), // down
        'GBP': _quote(1, 1, 0), // flat
      },
    );
    await repo.refresh();
    final prices = await repo.watchPrices().firstWhere((l) => l.length == 3);
    PriceDirection dir(String id) =>
        prices.firstWhere((p) => p.assetId == id).quote.changeDirection;
    expect(dir('usd_try'), PriceDirection.up);
    expect(dir('eur_try'), PriceDirection.down);
    expect(dir('gbp_try'), PriceDirection.flat);
  });

  // ---------------------------------------------------------------------------
  // Stale hesaplama
  // ---------------------------------------------------------------------------

  test('2 dakikadan eski updatedAt için isStale=true', () async {
    api.next = _response(
      updateDate: DateTime.now().subtract(const Duration(minutes: 3)),
      rates: {'USD': _quote(1, 1, 0)},
    );
    await repo.refresh();
    final prices = await repo.watchPrices().firstWhere((l) => l.isNotEmpty);
    expect(prices.single.isStale, isTrue);
  });

  test('taze updatedAt için isStale=false', () async {
    api.next = _response(
      updateDate: DateTime.now(),
      rates: {'USD': _quote(1, 1, 0)},
    );
    await repo.refresh();
    final prices = await repo.watchPrices().firstWhere((l) => l.isNotEmpty);
    expect(prices.single.isStale, isFalse);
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
    expect((await db.priceQuotesDao.watchAll().first).single.sell, 46.6);

    // Sonra hata fırlat.
    api.errorToThrow = const TruncgilApiException('İnternet bağlantısı yok');
    final result = await repo.refresh();

    expect(result, isA<RefreshFailure>());
    expect((result as RefreshFailure).error, isA<TruncgilApiException>());

    // DB hâlâ eski veriyi tutuyor — bozulmadı.
    final quotes = await db.priceQuotesDao.watchAll().first;
    expect(quotes.length, 1);
    expect(quotes.single.sell, 46.6);
  });

  // ---------------------------------------------------------------------------
  // Mapping edge-case
  // ---------------------------------------------------------------------------

  test('mapping karşılığı olmayan key (ONS) crash etmeden atlanır', () async {
    api.next = _response(
      updateDate: DateTime.now(),
      rates: {
        'USD': _quote(46.5, 46.6, 0.3),
        'ONS': _quote(0, 0, 0), // mapping'de yok
        'UNKNOWN_KEY': _quote(1, 1, 0), // mapping'de yok
      },
    );
    final result = await repo.refresh();
    expect(result, isA<RefreshSuccess>());
    expect((result as RefreshSuccess).updatedCount, 1); // sadece USD yazıldı

    final quotes = await db.priceQuotesDao.watchAll().first;
    expect(quotes.map((q) => q.assetId).toList(), ['usd_try']);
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
}
