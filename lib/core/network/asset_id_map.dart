/// Uygulama içi assetId → API key eşlemesi. Anahtarlar tarihsel olarak
/// Truncgil'in isimlendirmesini taşıyor (AltinApiClient altinapi
/// sembollerini bu isimlere çeviriyor, bkz. altinapi_client.dart) — böylece
/// bu harita ve PriceRepository kaynak değişse de değişmiyor.
///
/// Birden fazla assetId aynı API anahtarını paylaşabilir (ör. 'has_altin' ve
/// 'ayar_24' ikisi de 'HAS' okur) — bu yüzden PriceRepository bu haritada
/// (assetId → key) dolaşır, tersten (key → assetId) değil.
/// Not: Gram Altın (işçilikli), İkibuçuk, Beşli, Ata, Ons, Gümüş, Dövizler
/// kaldırıldı — v16'dan itibaren sadece altın birimleri var.
const assetIdToApiKey = <String, String>{
  'ceyrek': 'CEYREKALTIN',
  'yarim': 'YARIMALTIN',
  'tam': 'TAMALTIN',
  // "HAS" (24 ayar Has altın). 'ayar_24' ("1gr24k") aynı veriyi ayrı satır olarak gösterir.
  'has_altin': 'HAS',
  'ayar_24': 'HAS',
  'ayar_22': 'AYAR22', // "1gr22k"
};
