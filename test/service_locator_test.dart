// Servis lokatörü smoke testi — setupLocator kayıtları çökme olmadan tamamlıyor,
// factory vs singleton davranışı doğru. DB açılmaz (LazyDatabase), path_provider
// tetiklenmez; reset(dispose:false) ile DB close çağrısından kaçınılır.
// flutter test test/service_locator_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:efes/core/database/database.dart';
import 'package:efes/core/di/service_locator.dart';
import 'package:efes/core/network/truncgil_api_client.dart';
import 'package:efes/features/prices/bloc/prices_bloc.dart';
import 'package:efes/features/prices/data/price_repository.dart';

void main() {
  tearDown(() => sl.reset());

  test('setupLocator tüm kayıtları çökme olmadan tamamlıyor', () async {
    await setupLocator();

    expect(sl.isRegistered<AppDatabase>(), isTrue);
    expect(sl.isRegistered<AssetsDao>(), isTrue);
    expect(sl.isRegistered<PriceQuotesDao>(), isTrue);
    expect(sl.isRegistered<PortfolioItemsDao>(), isTrue);
    expect(sl.isRegistered<TruncgilApiClient>(), isTrue);
    expect(sl.isRegistered<PriceRepository>(), isTrue);
    expect(sl.isRegistered<PricesBloc>(), isTrue);
  });

  test('PricesBloc factory: her çözümde yeni instance', () async {
    await setupLocator();
    final a = sl<PricesBloc>();
    final b = sl<PricesBloc>();
    expect(identical(a, b), isFalse);
    await a.close();
    await b.close();
  });

  test('Repository ve ApiClient singleton: aynı instance', () async {
    await setupLocator();
    expect(identical(sl<TruncgilApiClient>(), sl<TruncgilApiClient>()), isTrue);
    expect(identical(sl<PriceRepository>(), sl<PriceRepository>()), isTrue);
  });
}
