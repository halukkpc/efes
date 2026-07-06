/// Uygulama içi assetId → API key eşlemesi. Anahtarlar tarihsel olarak
/// Truncgil'in isimlendirmesini taşıyor (AltinApiClient altinapi
/// sembollerini bu isimlere çeviriyor, bkz. altinapi_client.dart) — böylece
/// bu harita ve PriceRepository kaynak değişse de değişmiyor.
///
/// Birden fazla assetId aynı API anahtarını paylaşabilir (ör. 'has_altin' ve
/// 'ayar_24' ikisi de 'HAS' okur) — bu yüzden PriceRepository bu haritada
/// (assetId → key) dolaşır, tersten (key → assetId) değil.
/// Not: Gram Altın (işçilikli), İkibuçuk, Beşli, Ata, Ons kaldırıldı —
/// altinapi karşılığı yok ya da kapsam dışı bırakıldı (bkz. v9-v12
/// migration'ları, assets_dao.dart).
const assetIdToApiKey = <String, String>{
  'ceyrek': 'CEYREKALTIN',
  'yarim': 'YARIMALTIN',
  'tam': 'TAMALTIN',
  'usd_try': 'USD',
  'eur_try': 'EUR',
  'gbp_try': 'GBP',
  // "Gautry" — altinapi'nin ALTIN sembolünden doğrudan gelir (has altın,
  // 24 ayar). 'ayar_24' ("1gr24k") aynı veriyi ayrı bir satır olarak gösterir.
  'has_altin': 'HAS',
  'ayar_24': 'HAS',
  'ayar_22': 'AYAR22', // "1gr22k"
  'gumus': 'GUMUS',
};
