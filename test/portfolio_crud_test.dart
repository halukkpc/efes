// PortfolioBloc CRUD testi — in-memory Drift.
// Ekle/Sil/Güncelle event'leri DB'ye yazar; Bloc emit ETMEZ, Drift watchAll()
// stream'i _PortfolioDataChanged'i tetikleyip yeni PortfolioLoaded üretir.
// flutter test test/portfolio_crud_test.dart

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

  Future<int> insertItem(String assetId, double amount, double avgCost) =>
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
    'PortfolioItemAdded → kalem eklenir (items.length 0 → 1)',
    build: build,
    act: (bloc) async {
      bloc.add(const PortfolioSubscriptionRequested());
      await Future<void>.delayed(const Duration(milliseconds: 50));
      bloc.add(
        const PortfolioItemAdded(
          assetId: 'gram_altin',
          amount: 10,
          avgCostTry: 3000,
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 50));
    },
    expect: () => [
      isA<PortfolioLoading>(),
      isA<PortfolioLoaded>().having((s) => s.items, 'items', isEmpty),
      isA<PortfolioLoaded>()
          .having((s) => s.items.length, 'items.length', 1)
          .having((s) => s.items.first.assetId, 'assetId', 'gram_altin')
          .having((s) => s.totalCostTry, 'totalCostTry', 30000.0),
    ],
  );

  blocTest<PortfolioBloc, PortfolioState>(
    'PortfolioItemDeleted → kalem silinir (items.length 1 → 0)',
    build: build,
    act: (bloc) async {
      final id = await insertItem('gram_altin', 10, 3000);
      bloc.add(const PortfolioSubscriptionRequested());
      await Future<void>.delayed(const Duration(milliseconds: 50));
      bloc.add(PortfolioItemDeleted(id: id));
      await Future<void>.delayed(const Duration(milliseconds: 50));
    },
    expect: () => [
      isA<PortfolioLoading>(),
      isA<PortfolioLoaded>().having((s) => s.items.length, 'items.length', 1),
      isA<PortfolioLoaded>().having((s) => s.items, 'items', isEmpty),
    ],
  );

  blocTest<PortfolioBloc, PortfolioState>(
    'PortfolioItemUpdated → amount + totalValue yeniden hesaplanır',
    build: build,
    act: (bloc) async {
      final id = await insertItem('gram_altin', 10, 3000); // değer 10×100=1000
      await setPrice('gram_altin', 100);
      bloc.add(const PortfolioSubscriptionRequested());
      await Future<void>.delayed(const Duration(milliseconds: 50));
      // amount 10 → 20 (değer 20×100=2000), assetId/addedAt korunur
      bloc.add(PortfolioItemUpdated(id: id, amount: 20, avgCostTry: 3000));
      await Future<void>.delayed(const Duration(milliseconds: 50));
    },
    expect: () => [
      isA<PortfolioLoading>(),
      isA<PortfolioLoaded>()
          .having((s) => s.totalValueTry, 'totalValueTry', 1000.0)
          .having((s) => s.items.first.amount, 'amount', 10.0),
      isA<PortfolioLoaded>()
          .having((s) => s.totalValueTry, 'totalValueTry', 2000.0)
          .having((s) => s.items.first.amount, 'amount', 20.0)
          .having((s) => s.items.first.assetId, 'assetId korunur', 'gram_altin')
          .having((s) => s.totalCostTry, 'totalCostTry', 60000.0),
    ],
  );

  // NOT: FK enforcement bu DB'de kapalı (database.dart'ta PRAGMA foreign_keys
  // yok), bu yüzden bilinmeyen assetId exception ATMAZ → kalem eklenir, Bloc
  // Loaded kalır (crash yok). Production'da picker yalnız geçerli seed asset
  // sunduğu için bu durum UI'dan ulaşılamaz; UI'da assetById null → satır gizlenir.
  blocTest<PortfolioBloc, PortfolioState>(
    'bilinmeyen assetId ile ekleme Bloc\'u düşürmez (Loaded kalır)',
    build: build,
    act: (bloc) async {
      bloc.add(const PortfolioSubscriptionRequested());
      await Future<void>.delayed(const Duration(milliseconds: 50));
      bloc.add(
        const PortfolioItemAdded(
          assetId: 'yok_boyle_asset',
          amount: 1,
          avgCostTry: 1,
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 50));
    },
    expect: () => [
      isA<PortfolioLoading>(),
      isA<PortfolioLoaded>().having((s) => s.items, 'items', isEmpty),
      isA<PortfolioLoaded>().having((s) => s.items.length, 'items.length', 1),
    ],
  );
}
