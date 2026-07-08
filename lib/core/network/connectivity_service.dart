import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';

import 'dio_client.dart';

/// Cihazın gerçek internet erişimini ölçen servisin soyut arayüzü.
///
/// [PriceRepository] somut sınıfa değil bu arayüze bağlanır — testlerde
/// deterministik bir sahte enjekte edilir, prod'da [ConnectivityServiceImpl]
/// kullanılır.
abstract class ConnectivityService {
  /// Cihaz internete gerçekten erişebiliyor mu.
  Future<bool> hasConnection();

  /// Ağ arayüzü durumu değiştikçe yayınlar: `true` = en az bir arayüz bağlı,
  /// `false` = hiç arayüz yok (Wi-Fi/veri kapalı). OS anında haber verdiği için
  /// bağlantı kesintisi periyodik tazelemeyi beklemeden yüzeye çıkar.
  ///
  /// Not: `true`, gerçek internet erişimini GARANTİ etmez (captive portal vb.);
  /// yalnızca "arayüz geri geldi, tazeleyip doğrula" sinyalidir — kesin doğrulama
  /// [hasConnection] iledir.
  Stream<bool> get onStatusChanged;
}

/// connectivity_plus + hafif erişilebilirlik (reachability) probe birleşimi.
///
/// connectivity_plus tek başına yalnızca "bir ağ arayüzü var mı" der (Wi-Fi'a
/// bağlı ama internet yok — captive portal, DNS düşük vb. — durumlarını
/// yakalamaz). Bu yüzden iki aşamalı kontrol yapılır:
///   1. Arayüz kontrolü (ucuz): hiç arayüz yoksa kesin offline.
///   2. Gerçek erişim probe'u: proxy'ye kısa timeout'lu HEAD isteği. Sunucudan
///      herhangi bir HTTP yanıtı (4xx/5xx dahil) dönerse erişim var demektir;
///      yalnızca bağlantı/timeout hatası offline sayılır.
class ConnectivityServiceImpl implements ConnectivityService {
  ConnectivityServiceImpl({
    Connectivity? connectivity,
    Dio? dio,
    String? probeUrl,
  }) : _connectivity = connectivity ?? Connectivity(),
       _dio = dio ?? DioClient.instance,
       _probeUrl = probeUrl ?? _defaultProbeUrl;

  /// Fiyat proxy'sinin kök adresi — hafif HEAD probe için hedef.
  static const _defaultProbeUrl =
      'https://efes-price-proxy.haluk-kpc.workers.dev';

  static const _probeTimeout = Duration(seconds: 3);

  final Connectivity _connectivity;
  final Dio _dio;
  final String _probeUrl;

  @override
  Stream<bool> get onStatusChanged => _connectivity.onConnectivityChanged.map(
    (results) => results.any((r) => r != ConnectivityResult.none),
  );

  @override
  Future<bool> hasConnection() async {
    // 1) Ağ arayüzü var mı? Hiç yoksa probe'a hiç gitme.
    final results = await _connectivity.checkConnectivity();
    if (results.every((r) => r == ConnectivityResult.none)) return false;

    // 2) Gerçekten erişilebilir mi?
    try {
      await _dio.head(
        _probeUrl,
        options: Options(
          sendTimeout: _probeTimeout,
          receiveTimeout: _probeTimeout,
        ),
      );
      return true;
    } on DioException catch (e) {
      // Sunucudan bir HTTP yanıtı geldiyse (ör. 404/405) erişim vardır;
      // yalnızca bağlantı kurulamama/timeout offline demektir.
      return e.response != null;
    }
  }
}

/// Her zaman "online" diyen, hiç durum-değişimi yaymayan stub. get_it bağlaması
/// yapılmadan çalışan testlerin/varsayılanların ihtiyacını karşılar (network
/// katmanı zaten ayrıca sahtelenir). Prod'da [ConnectivityServiceImpl] kullanılır.
class AlwaysOnlineConnectivity implements ConnectivityService {
  const AlwaysOnlineConnectivity();

  @override
  Future<bool> hasConnection() async => true;

  @override
  Stream<bool> get onStatusChanged => const Stream<bool>.empty();
}
