// Gerçek ağ çağrısı yapan integration test.
// Çalıştırmak için aktif internet bağlantısı gerekir.
// flutter test test/truncgil_api_client_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:efes/core/network/asset_id_map.dart';
import 'package:efes/core/network/truncgil_api_client.dart';

void main() {
  group('TruncgilApiClient — integration', () {
    late TruncgilApiClient client;

    setUp(() => client = TruncgilApiClient());

    test('fetchToday başarıyla döner ve meta parse edilir', () async {
      final response = await client.fetchToday();

      expect(response.rates, isNotEmpty);
      expect(response.meta.updateDate.year, greaterThanOrEqualTo(2026));
    });

    test('eşlenmiş tüm assetler API yanıtında mevcut', () async {
      final response = await client.fetchToday();

      for (final entry in assetIdToApiKey.entries) {
        final quote = response.rates[entry.value];
        expect(
          quote,
          isNotNull,
          reason: 'Eksik: ${entry.key} → ${entry.value}',
        );
      }
    });

    test('USD, GRA, EUR alış/satış/değişim değerleri gerçekçi aralıkta', () async {
      final response = await client.fetchToday();

      final usd = response.rates['USD']!;
      final gra = response.rates['GRA']!;
      final eur = response.rates['EUR']!;

      // ignore: avoid_print
      print(
        'USD  alış: ${usd.buying}  satış: ${usd.selling}  değişim: %${usd.change}',
      );
      // ignore: avoid_print
      print(
        'GRA  alış: ${gra.buying}  satış: ${gra.selling}  değişim: %${gra.change}',
      );
      // ignore: avoid_print
      print(
        'EUR  alış: ${eur.buying}  satış: ${eur.selling}  değişim: %${eur.change}',
      );

      expect(
        usd.selling,
        greaterThan(30),
        reason: 'USD/TRY < 30, gerçekçi değil',
      );
      expect(
        gra.selling,
        greaterThan(3000),
        reason: 'Gram altın < 3000 TL, gerçekçi değil',
      );
      expect(
        eur.selling,
        greaterThan(30),
        reason: 'EUR/TRY < 30, gerçekçi değil',
      );
    });
  });
}
