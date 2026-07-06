part of '../database.dart';

/// Tarihsel — yalnızca v3 migration'ının derlenebilmesi için tutulur (mevcut
/// kurulumlara o zaman Ons eklenmişti). Ons v12'de kaldırıldı
/// (kRemovedGoldAssetIdsV12); bu obje artık seed'e dahil DEĞİL.
final kOnsAsset = AssetsCompanion.insert(
  id: 'ons',
  name: 'Ons Altın',
  shortName: 'Ons',
  category: AssetCategory.gold,
  unit: 'ons',
  sortOrder: const Value(16),
);

/// v4 ile eklenen altın türevleri. Hepsi `gold` kategorisi → birleşik
/// "BİRİM" kartında görünür; kartta kısa ad gösterildiği için tek kelimelik
/// kısa adlar kullanılır. sortOrder mevcutların ardından.
/// Not: İkibuçuk/Beşli v9'da kaldırıldı (bkz. kRemovedGoldAssetIdsV9).
final kGoldCoinAssets = <AssetsCompanion>[
  // Has altın (24 ayar) — ekranda "Gautry" olarak gösterilir (isim aramada
  // "has" da eşleşsin diye açıklayıcı `name` korundu, `shortName` görünen).
  AssetsCompanion.insert(
    id: 'has_altin',
    name: '24 Ayar Has Altın',
    shortName: 'GAUTRY',
    category: AssetCategory.gold,
    unit: 'gram',
    sortOrder: const Value(0),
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

/// v9 ile kaldırılan altın kalemleri — yeni fiyat kaynağında (altinapi)
/// karşılığı yok, mevcut kurulumlardan silinir.
const kRemovedGoldAssetIdsV9 = <String>['ikibucuk', 'besli'];

/// v10 ile kaldırılan — Truncgil'e tamamen veda edildi (sadece altinapi
/// kullanılıyor); işçilikli Gram Altın'ın altinapi'de karşılığı yok.
const kRemovedGoldAssetIdsV10 = <String>['gram_altin'];

/// v12 ile kaldırılan — Ata Altın ve Ons, gösterilecek birim listesinden
/// çıkarıldı.
const kRemovedGoldAssetIdsV12 = <String>['ata', 'ons'];

/// v5 ile eklenen gümüş — altın değil (`metal` kategorisi), ama v12'den
/// itibaren ayrı bir kartı yok, "BİRİM" kartının son satırı. Fiyatı
/// altinapi'den gerçek gelir.
final kSilverAsset = AssetsCompanion.insert(
  id: 'gumus',
  name: 'Gram Gümüş',
  shortName: 'GÜMÜŞ',
  category: AssetCategory.metal,
  unit: 'gram',
  sortOrder: const Value(6),
);

/// v6 ile eklenen 22 ayar gram — altinapi'nin AYAR22 sembolünden doğrudan
/// gelir. Ekranda "1GR22K" olarak gösterilir.
final kAyar22Asset = AssetsCompanion.insert(
  id: 'ayar_22',
  name: '22 Ayar Altın',
  shortName: '1GR22K',
  category: AssetCategory.gold,
  unit: 'gram',
  sortOrder: const Value(4),
);

/// v12 ile eklenen — Gautry (has_altin) ile aynı kaynaktan (HAS) beslenen,
/// ekranda ayrı bir satır olarak "1GR24K" adıyla gösterilen ikinci kalem
/// (bkz. asset_id_map.dart — iki assetId, tek API anahtarı).
final kAyar24Asset = AssetsCompanion.insert(
  id: 'ayar_24',
  name: '24 Ayar Altın',
  shortName: '1GR24K',
  category: AssetCategory.gold,
  unit: 'gram',
  sortOrder: const Value(5),
);

/// v7 altın kartı sıralaması — tarihsel migration verisi, mevcut kurulumlara
/// o dönem yazılan sortOrder değerlerini belgeler. Güncel sıralama için
/// kSeedAssets'teki `sortOrder` değerleri ve v12 migration'ı geçerlidir.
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

/// v12 ile mevcut kurulumlara yazılan güncel "BİRİM" kart sıralaması —
/// Gautry, Çeyrek, Yarım, Tüm, 1gr22k, 1gr24k, Gümüş. kSeedAssets'teki
/// `sortOrder` değerleriyle BİREBİR aynı olmalı.
const kUnitSortOrderV12 = <String, int>{
  'has_altin': 0, // Gautry
  'ceyrek': 1,
  'yarim': 2,
  'tam': 3, // Tüm
  'ayar_22': 4, // 1gr22k
  'ayar_24': 5, // 1gr24k
  'gumus': 6, // Gümüş
};

/// 10 asset seed verisi (GAUTRY, ÇEYREK, YARIM, TÜM, 1GR22K, 1GR24K, GÜMÜŞ +
/// 3 döviz). DB ilk açılışta AssetsDao.seedIfEmpty() ile yüklenir. Tüm
/// isimler baştan büyük harfle yazılır — Dart'ın `toUpperCase()`'i Türkçe
/// i/İ ayrımını bilmediği için ("Sterlin" → "STERLIN" gibi yanlış sonuç
/// verir), çalışma zamanında çevirmek yerine veride büyük harf tutulur.
final kSeedAssets = <AssetsCompanion>[
  AssetsCompanion.insert(
    id: 'ceyrek',
    name: 'Çeyrek Altın',
    shortName: 'ÇEYREK',
    category: AssetCategory.gold,
    unit: 'adet',
    sortOrder: const Value(1),
  ),
  AssetsCompanion.insert(
    id: 'yarim',
    name: 'Yarım Altın',
    shortName: 'YARIM',
    category: AssetCategory.gold,
    unit: 'adet',
    sortOrder: const Value(2),
  ),
  AssetsCompanion.insert(
    id: 'tam',
    name: 'Tam Altın',
    shortName: 'TÜM',
    category: AssetCategory.gold,
    unit: 'adet',
    sortOrder: const Value(3),
  ),
  AssetsCompanion.insert(
    id: 'usd_try',
    name: 'DOLAR',
    shortName: 'USD',
    category: AssetCategory.currency,
    unit: r'$',
    sortOrder: const Value(5),
  ),
  AssetsCompanion.insert(
    id: 'eur_try',
    name: 'EURO',
    shortName: 'EUR',
    category: AssetCategory.currency,
    unit: '€',
    sortOrder: const Value(6),
  ),
  AssetsCompanion.insert(
    id: 'gbp_try',
    name: 'STERLİN',
    shortName: 'GBP',
    category: AssetCategory.currency,
    unit: '£',
    sortOrder: const Value(7),
  ),
  ...kGoldCoinAssets,
  kAyar22Asset,
  kAyar24Asset,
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
