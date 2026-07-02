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
  int get schemaVersion => 3;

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
