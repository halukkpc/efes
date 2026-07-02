part of '../database.dart';

/// ONS altını — Truncgil API'de Buying/Selling = 0 geldiğinden fiyatı
/// gram altından türetilir (1 ons = 31.1035 g, bkz. PriceRepository). Asset
/// metadata'sı burada; hem seed'e hem v3 migration'ına dahil.
final kOnsAsset = AssetsCompanion.insert(
  id: 'ons',
  name: 'Ons Altın',
  shortName: 'Ons',
  category: AssetCategory.gold,
  unit: 'ons',
  sortOrder: const Value(8),
);

/// 9 asset seed verisi (ONS dahil — fiyatı türetilir).
/// DB ilk açılışta AssetsDao.seedIfEmpty() ile yüklenir.
final kSeedAssets = <AssetsCompanion>[
  AssetsCompanion.insert(
    id: 'gram_altin',
    name: 'Gram Altın',
    shortName: 'Gram',
    category: AssetCategory.gold,
    unit: 'gram',
    sortOrder: const Value(0),
  ),
  AssetsCompanion.insert(
    id: 'ceyrek',
    name: 'Çeyrek Altın',
    shortName: 'Çeyrek',
    category: AssetCategory.gold,
    unit: 'adet',
    sortOrder: const Value(1),
  ),
  AssetsCompanion.insert(
    id: 'yarim',
    name: 'Yarım Altın',
    shortName: 'Yarım',
    category: AssetCategory.gold,
    unit: 'adet',
    sortOrder: const Value(2),
  ),
  AssetsCompanion.insert(
    id: 'tam',
    name: 'Tam Altın',
    shortName: 'Tam',
    category: AssetCategory.gold,
    unit: 'adet',
    sortOrder: const Value(3),
  ),
  AssetsCompanion.insert(
    id: 'ata',
    name: 'Ata Altın',
    shortName: 'Ata',
    category: AssetCategory.gold,
    unit: 'adet',
    sortOrder: const Value(4),
  ),
  kOnsAsset,
  AssetsCompanion.insert(
    id: 'usd_try',
    name: 'Dolar',
    shortName: 'USD',
    category: AssetCategory.currency,
    unit: r'$',
    sortOrder: const Value(5),
  ),
  AssetsCompanion.insert(
    id: 'eur_try',
    name: 'Euro',
    shortName: 'EUR',
    category: AssetCategory.currency,
    unit: '€',
    sortOrder: const Value(6),
  ),
  AssetsCompanion.insert(
    id: 'gbp_try',
    name: 'Sterlin',
    shortName: 'GBP',
    category: AssetCategory.currency,
    unit: '£',
    sortOrder: const Value(7),
  ),
];

@DriftAccessor(tables: [Assets])
class AssetsDao extends DatabaseAccessor<AppDatabase> with _$AssetsDaoMixin {
  AssetsDao(super.db);

  /// DB boşsa seed verisini yükler — idempotent, ikinci çağrıda etki etmez.
  Future<void> seedIfEmpty(List<AssetsCompanion> seedData) async {
    final existing = await select(assets).get();
    if (existing.isEmpty) {
      await batch((b) => b.insertAll(assets, seedData));
    }
  }

  // Favoriler önce, sonra sortOrder.
  Stream<List<Asset>> watchAll() =>
      (select(assets)..orderBy([
            (a) => OrderingTerm.desc(a.isFavorite),
            (a) => OrderingTerm.asc(a.sortOrder),
          ]))
          .watch();

  Future<List<Asset>> getAll() =>
      (select(assets)..orderBy([
            (a) => OrderingTerm.desc(a.isFavorite),
            (a) => OrderingTerm.asc(a.sortOrder),
          ]))
          .get();

  /// Bir varlığın favori durumunu ayarlar.
  Future<void> setFavorite(String id, bool value) =>
      (update(assets)..where((a) => a.id.equals(id))).write(
        AssetsCompanion(isFavorite: Value(value)),
      );
}
