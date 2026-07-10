import 'package:get_it/get_it.dart';

import '../../features/prices/bloc/prices_bloc.dart';
import '../../features/prices/data/price_repository.dart';
import '../database/database.dart';
import '../network/altinapi_client.dart';
import '../network/connectivity_service.dart';
import '../network/price_api_client.dart';
import '../settings/settings_controller.dart';
import '../update/update_service.dart';

/// Global servis lokatörü.
final GetIt sl = GetIt.instance;

/// Bağımlılık grafiğini kaydeder. main.dart'ta runApp'ten ÖNCE `await` edilir.
///
/// AppDatabase async kayıt GEREKTİRMEZ: `openConnection()` bir [LazyDatabase]
/// döndürür, path_provider await'i ilk sorguya kadar drift tarafından ertelenir.
/// Bu yüzden registerLazySingleton yeterli, main.dart'ta `sl.allReady()` yok.
Future<void> setupLocator() async {
  // 0) Ayarlar — bellek içi durum tutucu (tema + yenileme sıklığı).
  sl.registerLazySingleton<SettingsController>(() => SettingsController());

  // a) Veritabanı — lazy singleton, uygulama kapanınca/reset'te kapatılır.
  sl.registerLazySingleton<AppDatabase>(
    () => AppDatabase(AppDatabase.openConnection()),
    dispose: (db) => db.close(),
  );

  // b) DAO'lar — AppDatabase üzerinden.
  sl.registerLazySingleton<AssetsDao>(() => sl<AppDatabase>().assetsDao);
  sl.registerLazySingleton<PriceQuotesDao>(
    () => sl<AppDatabase>().priceQuotesDao,
  );

  // c) API client — arayüz (PriceApiClient) üzerinden kayıt. Fiyat kaynağı
  // altinapi (Cloudflare Worker üzerinden); Gram Altın için Truncgil fallback
  // AltinApiClient içinde otomatik yapılır (bkz. altinapi_client.dart).
  sl.registerLazySingleton<PriceApiClient>(() => AltinApiClient());

  // c2) Bağlantı servisi — connectivity_plus + hafif reachability probe.
  sl.registerLazySingleton<ConnectivityService>(
    () => ConnectivityServiceImpl(),
  );

  // c3) Zorunlu-güncelleme kontrolü — sürüm bilgisini fiyat yanıtından okur.
  sl.registerLazySingleton<UpdateService>(
    () => UpdateServiceImpl(sl<PriceApiClient>()),
  );

  // d) Repository — DAO + ApiClient + ConnectivityService inject; dispose ile
  // timer/stream temizlenir.
  sl.registerLazySingleton<PriceRepository>(
    () => PriceRepository(
      dao: sl<PriceQuotesDao>(),
      api: sl<PriceApiClient>(),
      connectivity: sl<ConnectivityService>(),
    ),
    dispose: (repo) => repo.dispose(),
  );

  // e) Bloc'lar — factory (her ihtiyaçta yeni instance); bağımlılıklar constructor'dan.
  sl.registerFactory<PricesBloc>(
    () => PricesBloc(
      sl<PriceRepository>(),
      sl<AssetsDao>(),
      connectivity: sl<ConnectivityService>(),
      // Yenileme aralığı bloc'un 2 sn varsayılanı — ayarlanabilir değil
      // (Ayarlar sayfası kaldırıldı; sıklık altinapi limitine sabitlendi).
    ),
  );
}
