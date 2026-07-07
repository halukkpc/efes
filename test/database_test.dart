// In-memory Drift testi — cihaz veya Flutter gerektirmez.
// flutter test test/database_test.dart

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
      '6 asset seed edilebiliyor (HAS/Çeyrek/Yarım/Tüm/1gr22k/1gr24k)',
      () async {
        await db.assetsDao.seedIfEmpty(kSeedAssets);
        final all = await db.assetsDao.getAll();

        expect(all.length, 6);
        expect(
          all.map((a) => a.id),
          containsAll(['has_altin', 'ayar_22', 'ayar_24']),
        );
        // v16'da kaldırıldı (gümüş, dövizler).
        expect(all.any((a) => a.id == 'gumus'), isFalse);
        expect(all.any((a) => a.id == 'usd_try'), isFalse);
        expect(all.any((a) => a.id == 'eur_try'), isFalse);
        expect(all.any((a) => a.id == 'gbp_try'), isFalse);
        // v8'de kaldırılanlar artık yok.
        expect(all.map((a) => a.id), isNot(contains('cumhuriyet')));
        expect(all.any((a) => a.id == 'ayar_14'), isFalse);
        // v9'da kaldırılanlar artık yok (altinapi karşılığı olmadığından).
        expect(all.any((a) => a.id == 'ikibucuk'), isFalse);
        expect(all.any((a) => a.id == 'besli'), isFalse);
        // v10'da kaldırıldı (Truncgil'e tamamen veda edildi).
        expect(all.any((a) => a.id == 'gram_altin'), isFalse);
        // v12'de kaldırıldı (Birim kartı listesinde yok).
        expect(all.any((a) => a.id == 'ata'), isFalse);
        expect(all.any((a) => a.id == 'ons'), isFalse);
        expect(all.first.id, 'has_altin'); // sortOrder 0, favori yok
      },
    );

    test(
      'seedIfEmpty idempotent — ikinci çağrı duplikasyon yaratmaz',
      () async {
        await db.assetsDao.seedIfEmpty(kSeedAssets);
        await db.assetsDao.seedIfEmpty(kSeedAssets);
        final all = await db.assetsDao.getAll();
        expect(all.length, 6);
      },
    );

    test(
      'BİRİM kartı sırasında (Gautry ilk, Çeyrek/Yarım/Tüm/1gr22k/1gr24k)',
      () async {
        await db.assetsDao.seedIfEmpty(kSeedAssets);
        final all = await db.assetsDao.getAll();
        final goldOrder = all
            .where((a) => a.category == AssetCategory.gold)
            .map((a) => a.id)
            .toList();

        expect(goldOrder, [
          'has_altin', // Gautry
          'ceyrek',
          'yarim',
          'tam', // Tüm
          'ayar_22', // 1gr22k
          'ayar_24', // 1gr24k
        ]);
      },
    );

    test('category TypeConverter doğru çalışıyor', () async {
      await db.assetsDao.seedIfEmpty(kSeedAssets);
      final all = await db.assetsDao.getAll();
      final has = all.firstWhere((a) => a.id == 'has_altin');
      final ceyrek = all.firstWhere((a) => a.id == 'ceyrek');
      expect(has.category, AssetCategory.gold);
      expect(ceyrek.category, AssetCategory.gold);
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
          assetId: 'has_altin',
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
        assetId: 'ceyrek',
        buy: 6200.0,
        sell: 6210.0,
        changePercent: 0.02,
        changeDirection: PriceDirection.up,
        updatedAt: DateTime(2026, 6, 30, 14, 0),
      );
      await db.priceQuotesDao.upsertQuote(baseQuote);

      final updated = PriceQuotesCompanion.insert(
        assetId: 'ceyrek',
        buy: 6220.0,
        sell: 6230.0,
        changePercent: 0.35,
        changeDirection: PriceDirection.up,
        updatedAt: DateTime(2026, 6, 30, 15, 0),
      );
      await db.priceQuotesDao.upsertQuote(updated);

      final quotes = await db.priceQuotesDao.watchAll().first;
      expect(quotes.length, 1); // hâlâ 1 satır
      expect(quotes.first.sell, 6230.0); // güncel değer
    });

    test('upsertAll 6 asset için batch çalışıyor', () async {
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
      expect(all.length, 6);
    });

    test('watchByAssetId belirli varlığı izliyor', () async {
      await db.priceQuotesDao.upsertQuote(
        PriceQuotesCompanion.insert(
          assetId: 'yarim',
          buy: 53.28,
          sell: 53.30,
          changePercent: -0.06,
          changeDirection: PriceDirection.down,
          updatedAt: DateTime(2026, 6, 30, 14, 32),
        ),
      );
      final q = await db.priceQuotesDao.watchByAssetId('yarim').first;
      expect(q, isNotNull);
      expect(q!.changeDirection, PriceDirection.down);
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
