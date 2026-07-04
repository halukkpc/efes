// PriceRow "flash" davranışı — fiyat değişince satır anlık renklenip sönmeli.
// Yükseliş → yeşil, düşüş → kırmızı, değişim yok → renk yok.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:efes/core/database/database.dart';
import 'package:efes/core/theme/app_theme.dart';
import 'package:efes/features/prices/data/models/price_with_status.dart';
import 'package:efes/features/prices/presentation/widgets/price_row.dart';
import 'package:efes/shared/mock/asset_category.dart';
import 'package:efes/shared/mock/price_direction.dart';

const _asset = Asset(
  id: 'gram_altin',
  name: 'Gram Altın',
  shortName: 'Gram',
  category: AssetCategory.gold,
  unit: 'gram',
  sortOrder: 0,
  isFavorite: false,
);

PriceWithStatus _price(double buy, double sell) => PriceWithStatus(
  quote: PriceQuote(
    assetId: 'gram_altin',
    buy: buy,
    sell: sell,
    changePercent: 1.0,
    changeDirection: PriceDirection.up,
    updatedAt: DateTime(2026, 7, 4, 12),
    source: 'truncgil',
  ),
  isStale: false,
);

Widget _app(PriceWithStatus price) => MaterialApp(
  theme: AppTheme.dark(),
  home: Scaffold(
    body: PriceRow(key: const ValueKey('row'), asset: _asset, price: price),
  ),
);

/// PriceRow'un kendi arka plan Material'ı (flash rengini taşıyan).
Material _rowMaterial(WidgetTester tester) => tester.widget<Material>(
  find
      .descendant(of: find.byType(PriceRow), matching: find.byType(Material))
      .first,
);

void main() {
  testWidgets('fiyat yükselince satır yeşil yanar ve söner', (tester) async {
    await tester.pumpWidget(_app(_price(100, 101)));
    expect(_rowMaterial(tester).color, Colors.transparent); // ilk kare: yok

    await tester.pumpWidget(_app(_price(102, 103))); // yükseliş
    await tester.pump(const Duration(milliseconds: 300)); // tutuş fazı

    final flashUp = _rowMaterial(tester).color!;
    expect(flashUp.a, greaterThan(0.2)); // görünür
    expect(flashUp.g, greaterThan(flashUp.r)); // yeşilimsi

    await tester.pump(const Duration(milliseconds: 1500)); // animasyon bitti
    expect(_rowMaterial(tester).color!.a, 0); // söndü
  });

  testWidgets('fiyat düşünce satır kırmızı yanar', (tester) async {
    await tester.pumpWidget(_app(_price(100, 101)));
    await tester.pumpWidget(_app(_price(98, 99))); // düşüş
    await tester.pump(const Duration(milliseconds: 300));

    final flashDown = _rowMaterial(tester).color!;
    expect(flashDown.a, greaterThan(0.2));
    expect(flashDown.r, greaterThan(flashDown.g)); // kırmızımsı

    await tester.pump(const Duration(milliseconds: 1500));
  });

  testWidgets('fiyat değişmeyince flash tetiklenmez', (tester) async {
    await tester.pumpWidget(_app(_price(100, 101)));
    await tester.pumpWidget(_app(_price(100, 101))); // aynı değerler
    await tester.pump(const Duration(milliseconds: 300));

    expect(_rowMaterial(tester).color, Colors.transparent);
  });
}
