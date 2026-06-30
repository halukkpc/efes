// Efes — temel smoke test.
// Uygulamanın kurulduğunu ve alt navigasyonun üç sekmesinin göründüğünü doğrular.

import 'package:flutter_test/flutter_test.dart';

import 'package:efes/app.dart';
import 'package:efes/core/constants/app_strings.dart';

void main() {
  testWidgets('App builds and shows the three navigation tabs', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const EfesApp());

    expect(find.text(AppStrings.tabPrices), findsWidgets);
    expect(find.text(AppStrings.tabPortfolio), findsWidgets);
    expect(find.text(AppStrings.tabConverter), findsWidgets);
  });
}
