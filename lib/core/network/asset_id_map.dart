/// Uygulama içi assetId → Truncgil API key eşlemesi.
///
/// ONS: API'de mevcut ama Buying/Selling = 0 (veri yok), mock_data'da
/// da karşılığı yok — eşlemeye dahil edilmedi. Sprint 3'te değerlendir.
const assetIdToApiKey = <String, String>{
  'gram_altin': 'GRA',
  'ceyrek': 'CEYREKALTIN',
  'yarim': 'YARIMALTIN',
  'tam': 'TAMALTIN',
  'ata': 'ATAALTIN',
  'usd_try': 'USD',
  'eur_try': 'EUR',
  'gbp_try': 'GBP',
  // Altın türevleri — Truncgil'de gerçek alış/satış veren kalemler.
  'has_altin': 'HAS', // 24 Ayar
  'ikibucuk': 'IKIBUCUKALTIN',
  'besli': 'BESLIALTIN',
  // v5: gümüş (altın değil, metal kategorisi).
  'gumus': 'GUMUS',
};

// const yapılamaz çünkü Map.fromEntries runtime hesaplama gerektirir.
final apiKeyToAssetId = Map<String, String>.fromEntries(
  assetIdToApiKey.entries.map((e) => MapEntry(e.value, e.key)),
);
