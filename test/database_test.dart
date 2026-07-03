// In-memory Drift testi — cihaz veya Flutter gerektirmez.
// flutter test test/database_test.dart

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:efes/core/database/database.dart';
import 'package:efes/shared/mock/asset_category.dart';
import 'package:efes/shared/mock/price_direction.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  // ---------------------------------------------------------------------------
  // AssetsDao
  // ---------------------------------------------------------------------------

  group('AssetsDao', () {
    test(
      '14 asset seed edilebiliyor (altınlar + 22/24 ayar + Ons + gümüş + döviz)',
      () async {
        await db.assetsDao.seedIfEmpty(kSeedAssets);
        final all = await db.assetsDao.getAll();

        expect(all.length, 14);
        expect(
          all.map((a) => a.id),
          containsAll(['gram_altin', 'usd_try', 'ons', 'gumus', 'ayar_22']),
        );
        // v8'de kaldırılanlar artık yok.
        expect(all.map((a) => a.id), isNot(contains('cumhuriyet')));
        expect(all.any((a) => a.id == 'ayar_14'), isFalse);
        expect(all.first.id, 'gram_altin'); // sortOrder 0, favori yok
      },
    );

    test(
      'seedIfEmpty idempotent — ikinci çağrı duplikasyon yaratmaz',
      () async {
        await db.assetsDao.seedIfEmpty(kSeedAssets);
        await db.assetsDao.seedIfEmpty(kSeedAssets);
        final all = await db.assetsDao.getAll();
        expect(all.length, 14);
      },
    );

    test('ALTIN kartı sırasında (ayarlılar Gram altında, Ons sonda)', () async {
      await db.assetsDao.seedIfEmpty(kSeedAssets);
      final all = await db.assetsDao.getAll();
      final goldOrder = all
          .where((a) => a.category == AssetCategory.gold)
          .map((a) => a.id)
          .toList();

      // Seed sırası, migration'ın kullandığı harita ile birebir eşleşmeli.
      expect(goldOrder, kGoldSortOrderV7.keys.toList());
      // İlk üç: Gram + 22/24 ayar yan yana.
      expect(goldOrder.take(3), ['gram_altin', 'ayar_22', 'has_altin']);
      expect(goldOrder.last, 'ons');
    });

    test('category TypeConverter doğru çalışıyor', () async {
      await db.assetsDao.seedIfEmpty(kSeedAssets);
      final all = await db.assetsDao.getAll();
      final gram = all.firstWhere((a) => a.id == 'gram_altin');
      final usd = all.firstWhere((a) => a.id == 'usd_try');
      expect(gram.category, AssetCategory.gold);
      expect(usd.category, AssetCategory.currency);
    });
  });

  // ---------------------------------------------------------------------------
  // PriceQuotesDao
  // ---------------------------------------------------------------------------

  group('PriceQuotesDao', () {
    setUp(() async {
      await db.assetsDao.seedIfEmpty(kSeedAssets);
    });

    test('upsert sonrası watchAll yeni veriyi yansıtıyor', () async {
      await db.priceQuotesDao.upsertQuote(
        PriceQuotesCompanion.insert(
          assetId: 'gram_altin',
          buy: 6080.06,
          sell: 6082.91,
          changePercent: 0.95,
          changeDirection: PriceDirection.up,
          updatedAt: DateTime(2026, 6, 30, 14, 32),
        ),
      );

      final quotes = await db.priceQuotesDao.watchAll().first;
      expect(quotes.length, 1);
      expect(quotes.first.sell, 6082.91);
      expect(quotes.first.changeDirection, PriceDirection.up);
      expect(quotes.first.source, 'truncgil'); // default değeri
    });

    test('upsert aynı assetId ile güncelleme yapar (PK çakışma)', () async {
      final baseQuote = PriceQuotesCompanion.insert(
        assetId: 'usd_try',
        buy: 46.65,
        sell: 46.67,
        changePercent: 0.02,
        changeDirection: PriceDirection.up,
        updatedAt: DateTime(2026, 6, 30, 14, 0),
      );
      await db.priceQuotesDao.upsertQuote(baseQuote);

      final updated = PriceQuotesCompanion.insert(
        assetId: 'usd_try',
        buy: 46.80,
        sell: 46.82,
        changePercent: 0.35,
        changeDirection: PriceDirection.up,
        updatedAt: DateTime(2026, 6, 30, 15, 0),
      );
      await db.priceQuotesDao.upsertQuote(updated);

      final quotes = await db.priceQuotesDao.watchAll().first;
      expect(quotes.length, 1); // hâlâ 1 satır
      expect(quotes.first.sell, 46.82); // güncel değer
    });

    test('upsertAll 14 asset için batch çalışıyor', () async {
      final quotes = kSeedAssets
          .map(
            (a) => PriceQuotesCompanion.insert(
              assetId: a.id.value,
              buy: 100.0,
              sell: 101.0,
              changePercent: 0.5,
              changeDirection: PriceDirection.up,
              updatedAt: DateTime.now(),
            ),
          )
          .toList();
      await db.priceQuotesDao.upsertAll(quotes);
      final all = await db.priceQuotesDao.watchAll().first;
      expect(all.length, 14);
    });

    test('watchByAssetId belirli varlığı izliyor', () async {
      await db.priceQuotesDao.upsertQuote(
        PriceQuotesCompanion.insert(
          assetId: 'eur_try',
          buy: 53.28,
          sell: 53.30,
          changePercent: -0.06,
          changeDirection: PriceDirection.down,
          updatedAt: DateTime(2026, 6, 30, 14, 32),
        ),
      );
      final q = await db.priceQuotesDao.watchByAssetId('eur_try').first;
      expect(q, isNotNull);
      expect(q!.changeDirection, PriceDirection.down);
    });
  });

  // ---------------------------------------------------------------------------
  // PortfolioItemsDao
  // ---------------------------------------------------------------------------

  group('PortfolioItemsDao', () {
    setUp(() async {
      await db.assetsDao.seedIfEmpty(kSeedAssets);
    });

    test('insert, update, delete CRUD tam çalışıyor', () async {
      final id = await db.portfolioItemsDao.insertItem(
        PortfolioItemsCompanion.insert(
          assetId: 'gram_altin',
          amount: 10.5,
          avgCostTry: 3980.0,
          addedAt: DateTime(2025, 3, 15),
        ),
      );

      var items = await db.portfolioItemsDao.watchAll().first;
      expect(items.length, 1);
      expect(items.first.amount, 10.5);

      await db.portfolioItemsDao.updateItem(
        PortfolioItemsCompanion(id: Value(id), amount: const Value(11.0)),
      );
      items = await db.portfolioItemsDao.watchAll().first;
      expect(items.first.amount, 11.0);

      await db.portfolioItemsDao.deleteItem(id);
      items = await db.portfolioItemsDao.watchAll().first;
      expect(items.isEmpty, isTrue);
    });
  });

  // ---------------------------------------------------------------------------
  // DateTime parse — API Meta_Data.Update_Date formatı
  // ---------------------------------------------------------------------------

  group('DateTime parse', () {
    test('Meta_Data.Update_Date formatı sorunsuz parse ediliyor', () {
      const raw = '2026-06-30 17:29:04';
      final dt = DateTime.parse(raw);
      expect(dt.year, 2026);
      expect(dt.month, 6);
      expect(dt.day, 30);
      expect(dt.hour, 17);
      expect(dt.minute, 29);
      expect(dt.second, 4);
    });
  });
}
