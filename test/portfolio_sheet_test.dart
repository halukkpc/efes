// AddPortfolioItemSheet widget testi — gerçek showModalBottomSheet akışı.
// Validation (boş submit → hata metinleri, onSubmit çağrılmaz) ve başarılı
// submit (onSubmit parse edilmiş değerlerle + sheet kapanır) doğrulanır.
// flutter test test/portfolio_sheet_test.dart

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:efes/core/constants/app_strings.dart';
import 'package:efes/core/database/database.dart';
import 'package:efes/core/theme/app_theme.dart';
import 'package:efes/features/portfolio/presentation/widgets/add_portfolio_item_sheet.dart';
import 'package:efes/shared/mock/asset_category.dart';

const _assets = <Asset>[
  Asset(
    id: 'gram_altin',
    name: 'Gram Altın',
    shortName: 'Gram',
    category: AssetCategory.gold,
    unit: 'gram',
    sortOrder: 0,
    isFavorite: false,
  ),
  Asset(
    id: 'usd_try',
    name: 'Dolar',
    shortName: 'USD',
    category: AssetCategory.currency,
    unit: r'$',
    sortOrder: 1,
    isFavorite: false,
  ),
];

/// Sheet'i gerçek modal olarak açan basit host — "AÇ" butonu.
Widget _host({required void Function(String, double, double) onSubmit}) {
  return MaterialApp(
    theme: AppTheme.dark(),
    home: Scaffold(
      body: Builder(
        builder: (context) => Center(
          child: ElevatedButton(
            onPressed: () => AddPortfolioItemSheet.show(
              context,
              assets: _assets,
              onSubmit: onSubmit,
            ),
            child: const Text('AÇ'),
          ),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('boş submit → validation hataları görünür, onSubmit çağrılmaz', (
    tester,
  ) async {
    final captured = <List<Object>>[];
    await tester.pumpWidget(
      _host(onSubmit: (a, amt, c) => captured.add([a, amt, c])),
    );

    await tester.tap(find.text('AÇ'));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.addPortfolioItemTitle), findsOneWidget);

    await tester.tap(find.text(AppStrings.actionSave));
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.validationSelectAsset), findsOneWidget);
    expect(find.text(AppStrings.validationInvalidAmount), findsOneWidget);
    expect(find.text(AppStrings.validationInvalidCost), findsOneWidget);
    expect(captured, isEmpty);
  });

  testWidgets(
    'geçerli submit → onSubmit parse edilmiş değerlerle + sheet kapanır',
    (tester) async {
      final captured = <List<Object>>[];
      await tester.pumpWidget(
        _host(onSubmit: (a, amt, c) => captured.add([a, amt, c])),
      );

      await tester.tap(find.text('AÇ'));
      await tester.pumpAndSettle();

      // Varlık çipini seç (shortName "Gram")
      await tester.tap(find.text('Gram'));
      await tester.pump();

      // Miktar + maliyet alanları (sırayla amount, cost)
      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), '10');
      await tester.enterText(fields.at(1), '3000');

      await tester.tap(find.text(AppStrings.actionSave));
      await tester.pumpAndSettle();

      expect(captured, [
        ['gram_altin', 10.0, 3000.0],
      ]);
      // Sheet kapandı
      expect(find.text(AppStrings.addPortfolioItemTitle), findsNothing);
    },
  );
}
