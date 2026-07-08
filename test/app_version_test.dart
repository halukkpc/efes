// AppVersion — saf semantik sürüm karşılaştırma testleri.
// flutter test test/app_version_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:efes/core/update/app_version.dart';

void main() {
  group('AppVersion.compare', () {
    test('eşit sürümler 0 döner', () {
      expect(AppVersion.compare('1.0.0', '1.0.0'), 0);
      expect(AppVersion.compare('2.3.4', '2.3.4'), 0);
    });

    test('sayısal (leksik değil) karşılaştırma — 1.10 > 1.9', () {
      expect(AppVersion.compare('1.10.0', '1.9.0'), greaterThan(0));
      expect(AppVersion.compare('1.9.0', '1.10.0'), lessThan(0));
    });

    test('eksik parçalar 0 kabul edilir — 1.2 == 1.2.0', () {
      expect(AppVersion.compare('1.2', '1.2.0'), 0);
      expect(AppVersion.compare('1.2.1', '1.2'), greaterThan(0));
    });

    test('build/pre-release eki yok sayılır', () {
      expect(AppVersion.compare('1.0.0+5', '1.0.0'), 0);
      expect(AppVersion.compare('1.0.0-beta', '1.0.0'), 0);
      expect(AppVersion.compare('1.0.1+2', '1.0.0+9'), greaterThan(0));
    });

    test('sayısal olmayan parça 0 sayılır (çökmez)', () {
      expect(AppVersion.compare('1.x.0', '1.0.0'), 0);
    });
  });

  group('AppVersion.isBelow', () {
    test('mevcut, minimumun altındaysa true', () {
      expect(AppVersion.isBelow('1.0.0', '1.1.0'), isTrue);
      expect(AppVersion.isBelow('1.9.0', '1.10.0'), isTrue);
    });

    test('mevcut, minimuma eşit ya da üstündeyse false', () {
      expect(AppVersion.isBelow('1.1.0', '1.1.0'), isFalse);
      expect(AppVersion.isBelow('2.0.0', '1.9.9'), isFalse);
    });
  });
}
