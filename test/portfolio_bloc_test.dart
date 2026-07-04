// PortfolioBloc testi — in-memory Drift, iki stream merge doğrulaması.
// CRUD UI yok; test için DB'ye doğrudan seed yazılır.
// flutter test test/portfolio_bloc_test.dart

import 'package:bloc_test/bloc_test.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:efes/core/database/database.dart';
import 'package:efes/features/portfolio/bloc/portfolio_bloc.dart';
import 'package:efes/shared/mock/price_direction.dart';

void main() {
  late AppDatabase db;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    await db.assetsDao.seedIfEmpty(kSeedAssets);
  });

  tearDown(() async => db.close());

  PortfolioBloc build() => PortfolioBloc(
    assetsDao: db.assetsDao,
    portfolioItemsDao: db.portfolioItemsDao,
    priceQuotesDao: db.priceQuotesDao,
  );

  Future<void> addItem(String assetId, double amount, double avgCost) =>
      db.portfolioItemsDao.insertItem(
        PortfolioItemsCompanion.insert(
          assetId: assetId,
          amount: amount,
          avgCostTry: avgCost,
          addedAt: DateTime(2025, 1, 1),
        ),
      );

  Future<void> setPrice(String assetId, double sell) =>
      db.priceQuotesDao.upsertQuote(
        PriceQuotesCompanion.insert(
          assetId: assetId,
          buy: sell,
          sell: sell,
          changePercent: 0,
          changeDirection: PriceDirection.flat,
          updatedAt: DateTime(2026, 7, 1),
        ),
      );

  blocTest<PortfolioBloc, PortfolioState>(
    'SubscriptionRequested + boş DB → PortfolioLoaded(items boş)',
    build: build,
    act: (bloc) => bloc.add(const PortfolioSubscriptionRequested()),
    wait: const Duration(milliseconds: 60),
    expect: () => [
      isA<PortfolioLoading>(),
      isA<PortfolioLoaded>()
          .having((s) => s.items, 'items', isEmpty)
          .having((s) => s.totalValueTry, 'totalValueTry', 0.0),
    ],
  );

  blocTest<PortfolioBloc, PortfolioState>(
    'fiyat değişince totalValueTry yeniden hesaplanır',
    build: build,
    act: (bloc) async {
      await addItem('gram_altin', 10, 3000); // maliyet 30.000
      await setPrice('gram_altin', 100); // değer 1.000
      bloc.add(const PortfolioSubscriptionRequested());
      await Future<void>.delayed(const Duration(milliseconds: 50));
      await setPrice('gram_altin', 200); // değer 2.000
      await Future<void>.delayed(const Duration(milliseconds: 50));
    },
    expect: () => [
      isA<PortfolioLoading>(),
      isA<PortfolioLoaded>().having(
        (s) => s.totalValueTry,
        'totalValueTry',
        1000.0,
      ),
      isA<PortfolioLoaded>().having(
        (s) => s.totalValueTry,
        'totalValueTry',
        2000.0,
      ),
    ],
  );

  blocTest<PortfolioBloc, PortfolioState>(
    'fiyatı olmayan assetId crash etmez (sell=0 ile dahil)',
    build: build,
    act: (bloc) async {
      await addItem('gram_altin', 10, 50); // maliyet 500, fiyat YOK
      bloc.add(const PortfolioSubscriptionRequested());
      await Future<void>.delayed(const Duration(milliseconds: 60));
    },
    expect: () => [
      isA<PortfolioLoading>(),
      isA<PortfolioLoaded>()
          .having((s) => s.items.length, 'items.length', 1)
          .having((s) => s.totalValueTry, 'totalValueTry', 0.0)
          .having((s) => s.totalCostTry, 'totalCostTry', 500.0)
          .having((s) => s.todayChangeTry, 'todayChangeTry', -500.0),
    ],
  );

  blocTest<PortfolioBloc, PortfolioState>(
    'çok kalem + fiyat → totalValue/totalCost/kar-zarar doğru',
    build: build,
    act: (bloc) async {
      await addItem('gram_altin', 10, 3000); // maliyet 30.000, değer 40.000
      await addItem('usd_try', 100, 40); // maliyet 4.000, değer 4.600
      await setPrice('gram_altin', 4000);
      await setPrice('usd_try', 46);
      bloc.add(const PortfolioSubscriptionRequested());
      await Future<void>.delayed(const Duration(milliseconds: 60));
    },
    expect: () => [
      isA<PortfolioLoading>(),
      isA<PortfolioLoaded>()
          .having((s) => s.totalValueTry, 'totalValueTry', 44600.0)
          .having((s) => s.totalCostTry, 'totalCostTry', 34000.0)
          .having((s) => s.todayChangeTry, 'todayChangeTry', 10600.0),
    ],
  );

  test('close() iki subscription temizler (hang/throw yok)', () async {
    final bloc = build();
    bloc.add(const PortfolioSubscriptionRequested());
    await Future<void>.delayed(const Duration(milliseconds: 40));
    await bloc.close(); // subscription'lar cancel edilmezse burada takılırdı
  });
}
