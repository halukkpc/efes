// Efes — temel smoke test.
// Uygulamanın kurulduğunu ve alt navigasyonun üç sekmesinin göründüğünü doğrular.
// PricesPage artık sl<PricesBloc>() çözdüğü için test DI'ı in-memory DB +
// sahte repository ile kurar (gerçek network/timer'a girmez).

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:efes/app.dart';
import 'package:efes/core/constants/app_strings.dart';
import 'package:efes/core/database/database.dart';
import 'package:efes/core/di/service_locator.dart';
import 'package:efes/features/prices/bloc/prices_bloc.dart';

import 'helpers/fake_price_repository.dart';

void main() {
  late AppDatabase db;

  setUp(() async {
    await sl.reset();
    db = AppDatabase(NativeDatabase.memory());
    await db.assetsDao.seedIfEmpty(kSeedAssets);
    sl.registerSingleton<AppDatabase>(db);
    sl.registerSingleton<AssetsDao>(db.assetsDao);
    sl.registerFactory<PricesBloc>(
      () => PricesBloc(FakePriceRepository(db.priceQuotesDao), db.assetsDao),
    );
  });

  tearDown(() async {
    await sl.reset();
    await db.close();
  });

  testWidgets('App builds and shows the three navigation tabs', (tester) async {
    await tester.pumpWidget(const EfesApp());
    await tester.pump(const Duration(milliseconds: 50)); // assets getAll akışı

    expect(find.text(AppStrings.tabPrices), findsWidgets);
    expect(find.text(AppStrings.tabPortfolio), findsWidgets);
    expect(find.text(AppStrings.tabConverter), findsWidgets);
  });
}
