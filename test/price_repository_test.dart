// PriceRepository testi — in-memory Drift + sahte (deterministik) API.
// Gerçek network'e GİTMEZ; sabit TruncgilResponse objeleri kullanılır.
// flutter test test/price_repository_test.dart

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:efes/core/database/database.dart';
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

TruncgilResponse _response({
  required DateTime updateDate,
  required Map<String, TruncgilQuote> rates,
}) => TruncgilResponse(meta: TruncgilMeta(updateDate: updateDate), rates: rates);

/// [openSell] verilmezse açılış yok kabul edilir (worker henüz göndermemiş
/// gibi) — PriceRepository bu durumda o anki fiyatı geçici açılış sayar.
TruncgilQuote _quote(double buy, double sell, {double? openSell}) =>
    TruncgilQuote(buying: buy, selling: sell, openSelling: openSell);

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
      rates: {'USD': _quote(46.5, 46.6)},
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
    // Worker açılış vermedi (openSell null) → o anki fiyat geçici açılış,
    // değişim yok.
    expect(usd.quote.changeDirection, PriceDirection.flat);
    expect(usd.isStale, isFalse);
  });

  test('worker açılışına göre % değişim hesaplanır', () async {
    api.next = _response(
      updateDate: DateTime.now(),
      rates: {'USD': _quote(47.0, 47.1, openSell: 46.6)},
    );
    await repo.refresh();

    final prices = await repo.watchPrices().firstWhere((l) => l.isNotEmpty);
    final usd = prices.first;
    expect(usd.quote.changeDirection, PriceDirection.up);
    // (47.1 - 46.6) / 46.6 * 100
    expect(usd.quote.changePercent, closeTo(1.073, 0.01));
  });

  test('changeDirection changePercent işaretinden türetiliyor', () async {
    api.next = _response(
      updateDate: DateTime.now(),
      rates: {
        'USD': _quote(1, 1.1, openSell: 1), // up
        'EUR': _quote(1, 0.9, openSell: 1), // down
        'GBP': _quote(1, 1, openSell: 1), // flat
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
      rates: {'USD': _quote(1, 1)},
    );
    await repo.refresh();
    final prices = await repo.watchPrices().firstWhere((l) => l.isNotEmpty);
    expect(prices.single.isStale, isTrue);
  });

  test('taze updatedAt için isStale=false', () async {
    api.next = _response(
      updateDate: DateTime.now(),
      rates: {'USD': _quote(1, 1)},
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
        'USD': _quote(46.5, 46.6),
        'ONS': _quote(0, 0), // mapping'de yok
        'UNKNOWN_KEY': _quote(1, 1), // mapping'de yok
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
