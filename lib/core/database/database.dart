import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../shared/mock/asset_category.dart';
import '../../shared/mock/price_direction.dart';
import 'converters.dart';
import 'tables/assets_table.dart';
import 'tables/portfolio_items_table.dart';
import 'tables/price_quotes_table.dart';

part 'database.g.dart';
part 'daos/assets_dao.dart';
part 'daos/portfolio_items_dao.dart';
part 'daos/price_quotes_dao.dart';

@DriftDatabase(
  tables: [Assets, PriceQuotes, PortfolioItems],
  daos: [AssetsDao, PriceQuotesDao, PortfolioItemsDao],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  @override
  int get schemaVersion => 8;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (m, from, to) async {
      // v2: Assets.isFavorite eklendi.
      if (from < 2) {
        await m.addColumn(assets, assets.isFavorite);
      }
      // v3: ONS altını (fiyatı gram'dan türetilir) — mevcut kurulumlara ekle.
      if (from < 3) {
        await into(assets).insert(kOnsAsset, mode: InsertMode.insertOrIgnore);
      }
      // v4: Altın türevleri (Has, Cumhuriyet, ziynet, ayarlı) — mevcutlara ekle.
      if (from < 4) {
        await batch((b) {
          b.insertAll(assets, kGoldCoinAssets, mode: InsertMode.insertOrIgnore);
        });
      }
      // v5: Gümüş (metal kategorisi) — mevcut kurulumlara ekle.
      if (from < 5) {
        await into(
          assets,
        ).insert(kSilverAsset, mode: InsertMode.insertOrIgnore);
      }
      // v6: 22 ayar (has'tan türetilir) ekle + mevcut 'Has' → '24 Ayar' adı.
      if (from < 6) {
        await into(
          assets,
        ).insert(kAyar22Asset, mode: InsertMode.insertOrIgnore);
        await (update(assets)..where((a) => a.id.equals('has_altin'))).write(
          const AssetsCompanion(
            name: Value('24 Ayar Has Altın'),
            shortName: Value('24 Ayar'),
          ),
        );
      }
      // v7: Altın kartı yeniden sıralandı — ayarlılar (14/18/22/24) Gram'ın
      // hemen altında; sarraf/ziynet ortada; Ons en sonda. Mevcut kurulumlara
      // yeni sortOrder yazılır (yeni kurulumlar seed'den zaten alır).
      if (from < 7) {
        await batch((b) {
          kGoldSortOrderV7.forEach((id, order) {
            b.update(
              assets,
              AssetsCompanion(sortOrder: Value(order)),
              where: (a) => a.id.equals(id),
            );
          });
        });
      }
      // v8: Bazı altın kalemleri kaldırıldı (14/18 Ayar, Bilezik, Gremse, Hamit,
      // Reşat, Cumhuriyet). Önce fiyat kayıtları, sonra varlık satırları silinir.
      if (from < 8) {
        await (delete(
          priceQuotes,
        )..where((q) => q.assetId.isIn(kRemovedGoldAssetIdsV8))).go();
        await (delete(
          assets,
        )..where((a) => a.id.isIn(kRemovedGoldAssetIdsV8))).go();
      }
    },
  );

  /// Fiziksel SQLite bağlantısı — arka plan izolate'ında çalışır.
  /// get_it kaydı: getIt.registerSingleton(AppDatabase(AppDatabase.openConnection()))
  static LazyDatabase openConnection() {
    return LazyDatabase(() async {
      final dir = await getApplicationDocumentsDirectory();
      final file = File(p.join(dir.path, 'efes.sqlite'));
      return NativeDatabase.createInBackground(file);
    });
  }
}
