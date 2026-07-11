// Efes — temel smoke test.
// Uygulamanın kurulduğunu, alt navigasyonun dört sekmesinin göründüğünü ve
// sekme geçişinin çalıştığını doğrular.
// PricesPage sl'den Bloc çözüyor; test DI'ı in-memory DB + sahte repository ile kurar.

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:efes/app.dart';
import 'package:efes/core/constants/app_strings.dart';
import 'package:efes/core/database/database.dart';
import 'package:efes/core/di/service_locator.dart';
import 'package:efes/core/settings/settings_controller.dart';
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
    sl.registerSingleton<PriceQuotesDao>(db.priceQuotesDao);
    sl.registerFactory<PricesBloc>(
      () => PricesBloc(FakePriceRepository(db.priceQuotesDao), db.assetsDao),
    );
    sl.registerLazySingleton<SettingsController>(() => SettingsController());
  });

  tearDown(() async {
    await sl.reset();
    await db.close();
  });

  testWidgets(
    'App builds, alt navigasyonun dört sekmesini gösterir ve sayfa değiştirir',
    (tester) async {
      await tester.pumpWidget(const EfesApp());
      // Açılış ekranı ~1.8 sn sonra RootShell'e geçer — zamanı ilerlet.
      await tester.pump(const Duration(seconds: 2)); // splash timer ateşlenir
      await tester.pump(const Duration(milliseconds: 500)); // route geçişi
      await tester.pump(
        const Duration(milliseconds: 100),
      ); // assets getAll akışı

      expect(find.text(AppStrings.tabPrices), findsWidgets);
      expect(find.text(AppStrings.tabInstagram), findsWidgets);
      expect(find.text(AppStrings.tabHarita), findsWidgets);
      expect(find.text(AppStrings.tabContact), findsWidgets);
      // Marka şeridi her sekmede görünür.
      expect(find.text(AppStrings.brandName), findsWidgets);

      // Hakkında'ya geç — sayfa değişmeli.
      // Not: pumpAndSettle() KULLANILMAZ — AppDisclaimerFooter'daki marquee
      // sürekli çalışan bir Ticker kullanır (bkz. app_disclaimer_footer.dart),
      // bu yüzden animasyon hiç "settle" olmaz; sabit süreli pump() ile
      // sayfa geçiş fade'ini bekliyoruz.
      await tester.tap(find.text(AppStrings.tabContact));
      await tester.pump(const Duration(milliseconds: 250)); // sayfa fade'i
      expect(find.text(AppStrings.aboutHeading), findsOneWidget);
    },
  );
}
