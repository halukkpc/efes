// UpdateService — sürüm bilgisini fiyat yanıtından okuyup karar üretir.
// Gerçek network yok; sahte PriceApiClient kullanılır. Fail-open doğrulanır.
// flutter test test/update_service_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:efes/core/network/models/truncgil_response.dart';
import 'package:efes/core/network/price_api_client.dart';
import 'package:efes/core/update/update_service.dart';

/// minAppVersion'ı test içinden ayarlanabilen sahte client.
class _FakeApi implements PriceApiClient {
  String? minAppVersion;
  Object? errorToThrow;

  @override
  Future<TruncgilResponse> fetchToday() async {
    final err = errorToThrow;
    if (err != null) throw err;
    return TruncgilResponse(
      meta: TruncgilMeta(
        updateDate: DateTime.now(),
        minAppVersion: minAppVersion,
      ),
      rates: const {},
    );
  }
}

void main() {
  late _FakeApi api;
  late UpdateService service;

  setUp(() {
    api = _FakeApi();
    service = UpdateServiceImpl(api);
  });

  test('minAppVersion mevcuttan yüksekse güncelleme zorunlu', () async {
    api.minAppVersion = '2.0.0';
    final decision = await service.check('1.0.0');
    expect(decision.updateRequired, isTrue);
  });

  test('minAppVersion mevcuta eşit/altındaysa zorunlu değil', () async {
    api.minAppVersion = '1.0.0';
    expect((await service.check('1.0.0')).updateRequired, isFalse);
    api.minAppVersion = '0.9.0';
    expect((await service.check('1.0.0')).updateRequired, isFalse);
  });

  test('minAppVersion yoksa (worker göndermemiş) zorunlu değil', () async {
    api.minAppVersion = null;
    expect((await service.check('1.0.0')).updateRequired, isFalse);
  });

  test('boş minAppVersion güvenli — zorunlu değil', () async {
    api.minAppVersion = '';
    expect((await service.check('1.0.0')).updateRequired, isFalse);
  });

  test('fetch hatası fail-open — asla engellemez', () async {
    api.errorToThrow = Exception('network patladı');
    final decision = await service.check('1.0.0');
    expect(decision.updateRequired, isFalse);
  });
}
