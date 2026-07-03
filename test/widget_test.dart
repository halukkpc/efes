// Efes — temel smoke test.
// Uygulamanın kurulduğunu ve alt navigasyonun üç sekmesinin göründüğünü doğrular.
// PricesPage/PortfolioPage artık sl'den Bloc çözüyor; test DI'ı in-memory DB +
// sahte repository ile kurar. PortfolioBloc gerçek drift STREAM'ine abone olunca
// teardown'da drift'in cleanup timer'ı FakeAsync'te asılı kalıyor; bu yüzden
// smoke test'te stub'lanır (portföy mantığı portfolio_bloc_test'te doğrulanıyor).

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:efes/app.dart';
import 'package:efes/core/constants/app_strings.dart';
import 'package:efes/core/database/database.dart';
import 'package:efes/core/di/service_locator.dart';
import 'package:efes/core/settings/settings_controller.dart';
import 'package:efes/features/converter/bloc/converter_bloc.dart';
import 'package:efes/features/portfolio/bloc/portfolio_bloc.dart';
import 'package:efes/features/prices/bloc/prices_bloc.dart';

import 'helpers/fake_price_repository.dart';

/// Drift stream'lerine abone olmayan PortfolioBloc — smoke test'te timer sızıntısını
/// önler. Tüm event'leri yutar, bloc PortfolioInitial'da kalır (skeleton render).
class _StubPortfolioBloc extends PortfolioBloc {
  _StubPortfolioBloc(AppDatabase db)
    : super(
        assetsDao: db.assetsDao,
        portfolioItemsDao: db.portfolioItemsDao,
        priceQuotesDao: db.priceQuotesDao,
      );

  @override
  void add(PortfolioEvent event) {}
}

/// Aynı gerekçeyle stub'lanan ConverterBloc — drift stream aboneliği yok,
/// ConverterInitial'da kalır (loader render). Converter mantığı
/// converter_bloc_test'te doğrulanıyor.
class _StubConverterBloc extends ConverterBloc {
  _StubConverterBloc(AppDatabase db)
    : super(assetsDao: db.assetsDao, priceQuotesDao: db.priceQuotesDao);

  @override
  void add(ConverterEvent event) {}
}

/// BozdurmaPage (4. sekme) has_altin fiyatını drift STREAM'inden dinler; bu da
/// FakeAsync'te asılı timer bırakır. Smoke test'te akışı boş/timer'sız stub'la
/// (bozdurma hesabı ileride ayrı bir testte doğrulanabilir).
class _StubPriceQuotesDao extends PriceQuotesDao {
  _StubPriceQuotesDao(super.db);

  @override
  Stream<PriceQuote?> watchByAssetId(String assetId) => Stream.value(null);
}

void main() {
  late AppDatabase db;

  setUp(() async {
    await sl.reset();
    db = AppDatabase(NativeDatabase.memory());
    await db.assetsDao.seedIfEmpty(kSeedAssets);
    sl.registerSingleton<AppDatabase>(db);
    sl.registerSingleton<AssetsDao>(db.assetsDao);
    // BozdurmaPage (4. sekme) has_altin fiyatını buradan dinler — timer'sız stub.
    sl.registerSingleton<PriceQuotesDao>(_StubPriceQuotesDao(db));
    sl.registerFactory<PricesBloc>(
      () => PricesBloc(FakePriceRepository(db.priceQuotesDao), db.assetsDao),
    );
    sl.registerFactory<PortfolioBloc>(() => _StubPortfolioBloc(db));
    sl.registerFactory<ConverterBloc>(() => _StubConverterBloc(db));
    sl.registerLazySingleton<SettingsController>(() => SettingsController());
  });

  tearDown(() async {
    await sl.reset();
    await db.close();
  });

  testWidgets('App builds and shows the four navigation tabs', (tester) async {
    await tester.pumpWidget(const EfesApp());
    // Açılış ekranı ~1.8 sn sonra RootShell'e geçer — zamanı ilerlet.
    await tester.pump(const Duration(seconds: 2)); // splash timer ateşlenir
    await tester.pump(const Duration(milliseconds: 500)); // route geçişi
    await tester.pump(const Duration(milliseconds: 100)); // assets getAll akışı

    expect(find.text(AppStrings.tabPrices), findsWidgets);
    expect(find.text(AppStrings.tabPortfolio), findsWidgets);
    expect(find.text(AppStrings.tabConverter), findsWidgets);
    expect(find.text(AppStrings.tabBozdurma), findsWidgets);
    // Marka şeridi her sekmede görünür.
    expect(find.text(AppStrings.brandName), findsWidgets);
  });
}
