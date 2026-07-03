// ShopInfo çalışma saatleri mantığı — Flutter/cihaz gerektirmez.
// flutter test test/shop_info_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:efes/core/constants/shop_info.dart';

void main() {
  group('ShopInfo.isOpenNow', () {
    test('hafta içi 08:30–18:30 arası açık', () {
      // Salı 12:00
      expect(ShopInfo.isOpenNow(DateTime(2026, 7, 7, 12, 0)), isTrue);
    });

    test('açılıştan önce kapalı (08:29)', () {
      expect(ShopInfo.isOpenNow(DateTime(2026, 7, 7, 8, 29)), isFalse);
    });

    test('açılış anında açık (08:30)', () {
      expect(ShopInfo.isOpenNow(DateTime(2026, 7, 7, 8, 30)), isTrue);
    });

    test('kapanış anında kapalı (18:30)', () {
      expect(ShopInfo.isOpenNow(DateTime(2026, 7, 7, 18, 30)), isFalse);
    });

    test('Cumartesi 16:00 açık (09:00–17:00)', () {
      // 2026-07-11 Cumartesi
      expect(ShopInfo.isOpenNow(DateTime(2026, 7, 11, 16, 0)), isTrue);
    });

    test('Cumartesi 17:30 kapalı', () {
      expect(ShopInfo.isOpenNow(DateTime(2026, 7, 11, 17, 30)), isFalse);
    });

    test('Pazar her saat kapalı', () {
      // 2026-07-12 Pazar
      expect(ShopInfo.isOpenNow(DateTime(2026, 7, 12, 12, 0)), isFalse);
      expect(ShopInfo.todayHours(DateTime(2026, 7, 12)).isClosed, isTrue);
    });
  });

  group('ShopHours.rangeText', () {
    test('açık gün "08:30–18:30" biçiminde', () {
      final mon = ShopInfo.todayHours(DateTime(2026, 7, 6)); // Pazartesi
      expect(mon.rangeText, '08:30–18:30');
    });

    test('kapalı gün "Kapalı"', () {
      final sun = ShopInfo.todayHours(DateTime(2026, 7, 12)); // Pazar
      expect(sun.rangeText, 'Kapalı');
    });
  });
}
