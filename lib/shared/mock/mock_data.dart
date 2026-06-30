import 'asset_category.dart';
import 'price_direction.dart';

// ---------------------------------------------------------------------------
// Veri modelleri — sade const sınıflar, freezed/equatable yok.
// ---------------------------------------------------------------------------

class MockAsset {
  final String id;
  final String name;
  final String shortName;
  final String unit;
  final AssetCategory category;

  /// Döviz/parite için para sembolü (`$`, `€`, `£`). Altın için null.
  final String? currencySymbol;

  const MockAsset({
    required this.id,
    required this.name,
    required this.shortName,
    required this.unit,
    required this.category,
    this.currencySymbol,
  });
}

class MockPriceQuote {
  final String assetId;
  final double buy;
  final double sell;
  final double changePercent;
  final PriceDirection direction;
  final DateTime updatedAt;

  const MockPriceQuote({
    required this.assetId,
    required this.buy,
    required this.sell,
    required this.changePercent,
    required this.direction,
    required this.updatedAt,
  });
}

class MockPortfolioItem {
  final int id;
  final String assetId;
  final double amount;
  final double avgCostTry;
  final DateTime addedAt;

  const MockPortfolioItem({
    required this.id,
    required this.assetId,
    required this.amount,
    required this.avgCostTry,
    required this.addedAt,
  });
}

// ---------------------------------------------------------------------------
// Statik listeler
// ---------------------------------------------------------------------------

const kAssets = [
  // Altın (5 varlık)
  MockAsset(
    id: 'gram_altin',
    name: 'Gram Altın',
    shortName: 'Gram',
    unit: 'gram',
    category: AssetCategory.gold,
  ),
  MockAsset(
    id: 'ceyrek',
    name: 'Çeyrek Altın',
    shortName: 'Çeyrek',
    unit: 'adet',
    category: AssetCategory.gold,
  ),
  MockAsset(
    id: 'yarim',
    name: 'Yarım Altın',
    shortName: 'Yarım',
    unit: 'adet',
    category: AssetCategory.gold,
  ),
  MockAsset(
    id: 'tam',
    name: 'Tam Altın',
    shortName: 'Tam',
    unit: 'adet',
    category: AssetCategory.gold,
  ),
  MockAsset(
    id: 'ata',
    name: 'Ata Altın',
    shortName: 'Ata',
    unit: 'adet',
    category: AssetCategory.gold,
  ),
  // Döviz (3 varlık)
  MockAsset(
    id: 'usd_try',
    name: 'Dolar',
    shortName: 'USD',
    unit: r'$',
    category: AssetCategory.currency,
    currencySymbol: r'$',
  ),
  MockAsset(
    id: 'eur_try',
    name: 'Euro',
    shortName: 'EUR',
    unit: '€',
    category: AssetCategory.currency,
    currencySymbol: '€',
  ),
  MockAsset(
    id: 'gbp_try',
    name: 'Sterlin',
    shortName: 'GBP',
    unit: '£',
    category: AssetCategory.currency,
    currencySymbol: '£',
  ),
];

// 4 yukarı / 3 aşağı / 1 sabit — gerçekçi Haziran 2026 fiyatları
final kQuotes = [
  MockPriceQuote(
    assetId: 'gram_altin',
    buy: 4152.00,
    sell: 4187.40,
    changePercent: 1.24,
    direction: PriceDirection.up,
    updatedAt: DateTime(2026, 6, 30, 14, 32),
  ),
  MockPriceQuote(
    assetId: 'ceyrek',
    buy: 6784.00,
    sell: 6822.50,
    changePercent: 0.82,
    direction: PriceDirection.up,
    updatedAt: DateTime(2026, 6, 30, 14, 32),
  ),
  MockPriceQuote(
    assetId: 'yarim',
    buy: 13568.00,
    sell: 13645.00,
    changePercent: 1.15,
    direction: PriceDirection.up,
    updatedAt: DateTime(2026, 6, 30, 14, 32),
  ),
  MockPriceQuote(
    assetId: 'tam',
    buy: 27136.00,
    sell: 27290.00,
    changePercent: 0.68,
    direction: PriceDirection.down,
    updatedAt: DateTime(2026, 6, 30, 14, 32),
  ),
  MockPriceQuote(
    assetId: 'ata',
    buy: 28480.00,
    sell: 28710.00,
    changePercent: 0.44,
    direction: PriceDirection.up,
    updatedAt: DateTime(2026, 6, 30, 14, 32),
  ),
  MockPriceQuote(
    assetId: 'usd_try',
    buy: 38.85,
    sell: 39.10,
    changePercent: 1.43,
    direction: PriceDirection.down,
    updatedAt: DateTime(2026, 6, 30, 14, 32),
  ),
  MockPriceQuote(
    assetId: 'eur_try',
    buy: 42.80,
    sell: 43.05,
    changePercent: 0.00,
    direction: PriceDirection.flat,
    updatedAt: DateTime(2026, 6, 30, 14, 32),
  ),
  MockPriceQuote(
    assetId: 'gbp_try',
    buy: 49.55,
    sell: 49.90,
    changePercent: 0.51,
    direction: PriceDirection.down,
    updatedAt: DateTime(2026, 6, 30, 14, 32),
  ),
];

// 3 portföy kalemi: 10,5 gr Gram Altın | 12 adet Çeyrek | 3000 USD
final kPortfolioItems = [
  MockPortfolioItem(
    id: 1,
    assetId: 'gram_altin',
    amount: 10.5,
    avgCostTry: 3980.00,
    addedAt: DateTime(2025, 3, 15),
  ),
  MockPortfolioItem(
    id: 2,
    assetId: 'ceyrek',
    amount: 12.0,
    avgCostTry: 6450.00,
    addedAt: DateTime(2025, 6, 1),
  ),
  MockPortfolioItem(
    id: 3,
    assetId: 'usd_try',
    amount: 3000.0,
    avgCostTry: 39.10,
    addedAt: DateTime(2025, 11, 20),
  ),
];

// ---------------------------------------------------------------------------
// Yardımcı erişimciler
// ---------------------------------------------------------------------------

MockPriceQuote quoteFor(String assetId) =>
    kQuotes.firstWhere((q) => q.assetId == assetId);

MockAsset assetFor(String assetId) =>
    kAssets.firstWhere((a) => a.id == assetId);
