// PricesBloc testi — bloc_test + ortak sahte repository + in-memory assets.
// flutter test test/prices_bloc_test.dart

import 'package:bloc_test/bloc_test.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:efes/core/database/database.dart';
import 'package:efes/core/network/models/truncgil_exception.dart';
import 'package:efes/features/prices/bloc/prices_bloc.dart';
import 'package:efes/features/prices/data/models/price_with_status.dart';
import 'package:efes/features/prices/data/models/refresh_result.dart';
import 'package:efes/shared/mock/price_direction.dart';

import 'helpers/fake_price_repository.dart';

PriceWithStatus _samplePrice({bool isStale = false}) => PriceWithStatus(
  quote: PriceQuote(
    assetId: 'ceyrek',
    buy: 6200.0,
    sell: 6205.0,
    changePercent: 0.3,
    changeDirection: PriceDirection.up,
    updatedAt: DateTime(2026, 7, 1, 12),
    source: 'altinapi',
  ),
  isStale: isStale,
);

void main() {
  late AppDatabase db;
  late FakePriceRepository fakeRepo;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    await db.assetsDao.seedIfEmpty(kSeedAssets);
    fakeRepo = FakePriceRepository(db.priceQuotesDao);
  });

  tearDown(() async {
    await fakeRepo.dispose();
    await db.close();
  });

  blocTest<PricesBloc, PricesState>(
    'SubscriptionRequested → PricesLoading, sonra ilk veride PricesLoaded (assets dolu)',
    build: () => PricesBloc(fakeRepo, db.assetsDao),
    act: (bloc) async {
      bloc.add(const PricesSubscriptionRequested());
      // Handler assets'i yükleyip stream'e abone olsun, sonra veri it.
      await Future<void>.delayed(const Duration(milliseconds: 10));
      fakeRepo.pushPrices([_samplePrice()]);
    },
    expect: () => [
      isA<PricesLoading>(),
      isA<PricesLoaded>()
          .having((s) => s.prices.length, 'prices.length', 1)
          .having((s) => s.assets.length, 'assets.length', 6)
          .having((s) => s.isRefreshing, 'isRefreshing', false),
    ],
    verify: (_) => expect(fakeRepo.startAutoRefreshCalls, 1),
  );

  blocTest<PricesBloc, PricesState>(
    'FavoriteToggled → varlık favori olur ve listede başa gelir',
    build: () => PricesBloc(fakeRepo, db.assetsDao),
    act: (bloc) async {
      bloc.add(const PricesSubscriptionRequested());
      await Future<void>.delayed(const Duration(milliseconds: 10));
      fakeRepo.pushPrices([_samplePrice()]);
      await Future<void>.delayed(const Duration(milliseconds: 10));
      // tam (sortOrder 3) favorilenince listenin en başına gelmeli.
      bloc.add(const PricesFavoriteToggled('tam'));
      await Future<void>.delayed(const Duration(milliseconds: 20));
    },
    expect: () => [
      isA<PricesLoading>(),
      isA<PricesLoaded>().having((s) => s.assets.length, 'assets', 6),
      isA<PricesLoaded>()
          .having((s) => s.assets.first.id, 'ilk varlık', 'tam')
          .having((s) => s.assets.first.isFavorite, 'favori', true),
    ],
  );

  blocTest<PricesBloc, PricesState>(
    'RefreshRequested → isRefreshing true, sonra false',
    build: () => PricesBloc(fakeRepo, db.assetsDao),
    seed: () => PricesLoaded(prices: [_samplePrice()], assets: const []),
    act: (bloc) => bloc.add(const PricesRefreshRequested()),
    expect: () => [
      isA<PricesLoaded>().having((s) => s.isRefreshing, 'isRefreshing', true),
      isA<PricesLoaded>().having((s) => s.isRefreshing, 'isRefreshing', false),
    ],
  );

  blocTest<PricesBloc, PricesState>(
    'RefreshFailure + DB verisi varken PricesLoaded korunur (offline-first)',
    build: () {
      fakeRepo.refreshResult = const RefreshFailure(
        TruncgilApiException('İnternet bağlantısı yok'),
      );
      return PricesBloc(fakeRepo, db.assetsDao);
    },
    seed: () => PricesLoaded(prices: [_samplePrice()], assets: const []),
    act: (bloc) => bloc.add(const PricesRefreshRequested()),
    expect: () => [
      isA<PricesLoaded>().having((s) => s.isRefreshing, 'isRefreshing', true),
      isA<PricesLoaded>().having((s) => s.isRefreshing, 'isRefreshing', false),
    ],
  );

  blocTest<PricesBloc, PricesState>(
    'RefreshFailure + veri yokken PricesError',
    build: () {
      fakeRepo.refreshResult = const RefreshFailure(
        TruncgilApiException('İnternet bağlantısı yok'),
      );
      return PricesBloc(fakeRepo, db.assetsDao);
    },
    // seed yok — state PricesInitial (gösterecek veri yok).
    act: (bloc) => bloc.add(const PricesRefreshRequested()),
    expect: () => [
      isA<PricesError>().having(
        (s) => s.message,
        'message',
        'İnternet bağlantısı yok',
      ),
    ],
  );

  test('close() aboneliği iptal eder ve stopAutoRefresh çağırır', () async {
    final bloc = PricesBloc(fakeRepo, db.assetsDao);
    bloc.add(const PricesSubscriptionRequested());
    await Future<void>.delayed(const Duration(milliseconds: 10));
    expect(fakeRepo.startAutoRefreshCalls, 1);

    await bloc.close();
    expect(fakeRepo.stopAutoRefreshCalls, 1);
  });
}
