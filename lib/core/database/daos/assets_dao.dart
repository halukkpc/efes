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
  sortOrder: const Value(16),
);

/// v4 ile eklenen altın türevleri (Has, Cumhuriyet, ziynet, ayarlı vb.).
/// Hepsi `gold` kategorisi → "ALTIN" kartında görünür; kartta kısa ad
/// gösterildiği için "Altın" sözcüğü tekrarlanmadan tek kelimelik kısa adlar.
/// Truncgil API'de gerçek alış/satış veren kalemler (Gümüş/Platin/Paladyum
/// bilinçli olarak hariç — onlar altın değil). sortOrder mevcutların ardından.
final kGoldCoinAssets = <AssetsCompanion>[
  // Has altın = 24 ayar; kartta "24 Ayar" olarak gösterilir (isim aramada
  // "has" da eşleşsin diye korundu).
  AssetsCompanion.insert(
    id: 'has_altin',
    name: '24 Ayar Has Altın',
    shortName: '24 Ayar',
    category: AssetCategory.gold,
    unit: 'gram',
    sortOrder: const Value(4),
  ),
  AssetsCompanion.insert(
    id: 'ikibucuk',
    name: 'İkibuçuk Altın',
    shortName: 'İkibuçuk',
    category: AssetCategory.gold,
    unit: 'adet',
    sortOrder: const Value(14),
  ),
  AssetsCompanion.insert(
    id: 'besli',
    name: 'Beşli Altın',
    shortName: 'Beşli',
    category: AssetCategory.gold,
    unit: 'adet',
    sortOrder: const Value(15),
  ),
];

/// v8 ile kaldırılan altın kalemleri — mevcut kurulumlardan silinir
/// (14/18 Ayar, Bilezik, Gremse, Hamit, Reşat, Cumhuriyet).
const kRemovedGoldAssetIdsV8 = <String>[
  'ayar_14',
  'ayar_18',
  'bilezik_22',
  'gremse',
  'hamit',
  'resat',
  'cumhuriyet',
];

/// v5 ile eklenen gümüş — altın değil (`metal` kategorisi), ALTIN ile DÖVİZ
/// arasında ayrı "GÜMÜŞ" kartında görünür. Fiyatı Truncgil'den gerçek gelir.
final kSilverAsset = AssetsCompanion.insert(
  id: 'gumus',
  name: 'Gram Gümüş',
  shortName: 'Gram',
  category: AssetCategory.metal,
  unit: 'gram',
  sortOrder: const Value(19),
);

/// v6 ile eklenen 22 ayar gram — Truncgil'de doğrudan yok (yalnızca 22 ayar
/// bilezik var), bu yüzden has altından türetilir: 22 ayar = has × 22/24
/// (bkz. PriceRepository). Metadata seed + v6 migration'ına dahil.
final kAyar22Asset = AssetsCompanion.insert(
  id: 'ayar_22',
  name: '22 Ayar Altın',
  shortName: '22 Ayar',
  category: AssetCategory.gold,
  unit: 'gram',
  sortOrder: const Value(3),
);

/// v7 altın kartı sıralaması — ayarlılar (22/24) Gram'ın altında, sarraf altınları
/// ortada, Ons en sonda. sortOrder'da boşluklar var (v8'de bazı kalemler silindi);
/// sıralama göreli olduğu için sorun değil. Seed `Value`'larıyla BİREBİR aynı
/// olmalı; migration mevcut kurulumlara bu değerleri yazar (bkz. database.dart v7).
const kGoldSortOrderV7 = <String, int>{
  'gram_altin': 0,
  'ayar_22': 3,
  'has_altin': 4, // 24 Ayar
  'ceyrek': 5,
  'yarim': 6,
  'tam': 7,
  'ata': 8,
  'ikibucuk': 14,
  'besli': 15,
  'ons': 16,
};

/// 14 asset seed verisi (5 altın + Has/İkibuçuk/Beşli + 22 Ayar + Ons + Gümüş +
/// 3 döviz). DB ilk açılışta AssetsDao.seedIfEmpty() ile yüklenir.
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
    sortOrder: const Value(5),
  ),
  AssetsCompanion.insert(
    id: 'yarim',
    name: 'Yarım Altın',
    shortName: 'Yarım',
    category: AssetCategory.gold,
    unit: 'adet',
    sortOrder: const Value(6),
  ),
  AssetsCompanion.insert(
    id: 'tam',
    name: 'Tam Altın',
    shortName: 'Tam',
    category: AssetCategory.gold,
    unit: 'adet',
    sortOrder: const Value(7),
  ),
  AssetsCompanion.insert(
    id: 'ata',
    name: 'Ata Altın',
    shortName: 'Ata',
    category: AssetCategory.gold,
    unit: 'adet',
    sortOrder: const Value(8),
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
  ...kGoldCoinAssets,
  kAyar22Asset,
  kSilverAsset,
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
