// ConverterBloc testi — in-memory Drift, deterministik fiyatlar.
// TRY pivot, tek yön sell: result = (amount × fromSell) / toSell.
// flutter test test/converter_bloc_test.dart

import 'package:bloc_test/bloc_test.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:efes/core/database/database.dart';
import 'package:efes/features/converter/bloc/converter_bloc.dart';
import 'package:efes/shared/mock/price_direction.dart';

void main() {
  late AppDatabase db;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    await db.assetsDao.seedIfEmpty(kSeedAssets);
  });

  tearDown(() async => db.close());

  ConverterBloc build() =>
      ConverterBloc(assetsDao: db.assetsDao, priceQuotesDao: db.priceQuotesDao);

  Future<void> setPrice(String assetId, double sell, {DateTime? updatedAt}) =>
      db.priceQuotesDao.upsertQuote(
        PriceQuotesCompanion.insert(
          assetId: assetId,
          buy: sell,
          sell: sell,
          changePercent: 0,
          changeDirection: PriceDirection.flat,
          updatedAt: updatedAt ?? DateTime.now(),
        ),
      );

  // Ortak fiyat kümesi: gram 6000, usd 40, eur 45.
  Future<void> seedPrices() async {
    await setPrice('gram_altin', 6000);
    await setPrice('usd_try', 40);
    await setPrice('eur_try', 45);
  }

  blocTest<ConverterBloc, ConverterState>(
    'Subscription → ConverterLoaded (default gram_altin→usd_try, 1×6000/40=150)',
    build: build,
    act: (bloc) async {
      await seedPrices();
      bloc.add(const ConverterSubscriptionRequested());
      await Future<void>.delayed(const Duration(milliseconds: 60));
    },
    expect: () => [
      isA<ConverterLoading>(),
      isA<ConverterLoaded>()
          .having((s) => s.fromAssetId, 'from', 'gram_altin')
          .having((s) => s.toAssetId, 'to', 'usd_try')
          .having((s) => s.result, 'result', 150.0),
    ],
  );

  blocTest<ConverterBloc, ConverterState>(
    'AmountChanged("10") → result = 10×6000/40 = 1500',
    build: build,
    act: (bloc) async {
      await seedPrices();
      bloc.add(const ConverterSubscriptionRequested());
      await Future<void>.delayed(const Duration(milliseconds: 60));
      bloc.add(const ConverterAmountChanged(rawInput: '10'));
      await Future<void>.delayed(const Duration(milliseconds: 20));
    },
    expect: () => [
      isA<ConverterLoading>(),
      isA<ConverterLoaded>().having((s) => s.result, 'result', 150.0),
      isA<ConverterLoaded>().having((s) => s.result, 'result', 1500.0),
    ],
  );

  blocTest<ConverterBloc, ConverterState>(
    'AmountChanged("abc") → result null (parse hatası)',
    build: build,
    act: (bloc) async {
      await seedPrices();
      bloc.add(const ConverterSubscriptionRequested());
      await Future<void>.delayed(const Duration(milliseconds: 60));
      bloc.add(const ConverterAmountChanged(rawInput: 'abc'));
      await Future<void>.delayed(const Duration(milliseconds: 20));
    },
    expect: () => [
      isA<ConverterLoading>(),
      isA<ConverterLoaded>().having((s) => s.result, 'result', 150.0),
      isA<ConverterLoaded>().having((s) => s.result, 'result', isNull),
    ],
  );

  blocTest<ConverterBloc, ConverterState>(
    'FromAssetChanged(eur_try) → result yeniden hesap (1×45/40=1.125)',
    build: build,
    act: (bloc) async {
      await seedPrices();
      bloc.add(const ConverterSubscriptionRequested());
      await Future<void>.delayed(const Duration(milliseconds: 60));
      bloc.add(const ConverterFromAssetChanged(assetId: 'eur_try'));
      await Future<void>.delayed(const Duration(milliseconds: 20));
    },
    expect: () => [
      isA<ConverterLoading>(),
      isA<ConverterLoaded>().having((s) => s.result, 'result', 150.0),
      isA<ConverterLoaded>()
          .having((s) => s.fromAssetId, 'from', 'eur_try')
          .having((s) => s.result, 'result', 1.125),
    ],
  );

  blocTest<ConverterBloc, ConverterState>(
    'Swapped → from/to yer değişti, result güncellendi (1×40/6000)',
    build: build,
    act: (bloc) async {
      await seedPrices();
      bloc.add(const ConverterSubscriptionRequested());
      await Future<void>.delayed(const Duration(milliseconds: 60));
      bloc.add(const ConverterSwapped());
      await Future<void>.delayed(const Duration(milliseconds: 20));
    },
    expect: () => [
      isA<ConverterLoading>(),
      isA<ConverterLoaded>().having((s) => s.result, 'result', 150.0),
      isA<ConverterLoaded>()
          .having((s) => s.fromAssetId, 'from', 'usd_try')
          .having((s) => s.toAssetId, 'to', 'gram_altin')
          .having((s) => s.rawInput, 'rawInput korunur', '1')
          .having((s) => s.result, 'result', closeTo(40 / 6000, 1e-9)),
    ],
  );

  blocTest<ConverterBloc, ConverterState>(
    'FROM == TO → collision auto-swap (from=usd_try, to=gram_altin)',
    build: build,
    act: (bloc) async {
      await seedPrices();
      bloc.add(const ConverterSubscriptionRequested());
      await Future<void>.delayed(const Duration(milliseconds: 60));
      // to zaten usd_try — from'a usd_try seçilirse çakışma
      bloc.add(const ConverterFromAssetChanged(assetId: 'usd_try'));
      await Future<void>.delayed(const Duration(milliseconds: 20));
    },
    expect: () => [
      isA<ConverterLoading>(),
      isA<ConverterLoaded>().having((s) => s.result, 'result', 150.0),
      isA<ConverterLoaded>()
          .having((s) => s.fromAssetId, 'from', 'usd_try')
          .having((s) => s.toAssetId, 'to (eski from)', 'gram_altin'),
    ],
  );

  blocTest<ConverterBloc, ConverterState>(
    'fiyat stream değişince result otomatik güncellenir (150 → 300)',
    build: build,
    act: (bloc) async {
      await seedPrices();
      bloc.add(const ConverterSubscriptionRequested());
      await Future<void>.delayed(const Duration(milliseconds: 60));
      await setPrice('gram_altin', 12000); // 1×12000/40 = 300
      await Future<void>.delayed(const Duration(milliseconds: 40));
    },
    expect: () => [
      isA<ConverterLoading>(),
      isA<ConverterLoaded>().having((s) => s.result, 'result', 150.0),
      isA<ConverterLoaded>().having((s) => s.result, 'result', 300.0),
    ],
  );

  blocTest<ConverterBloc, ConverterState>(
    'kullanılan fiyat >2dk bayatsa isStale=true',
    build: build,
    act: (bloc) async {
      await setPrice('gram_altin', 6000, updatedAt: DateTime(2020)); // bayat
      await setPrice('usd_try', 40); // taze
      bloc.add(const ConverterSubscriptionRequested());
      await Future<void>.delayed(const Duration(milliseconds: 60));
    },
    expect: () => [
      isA<ConverterLoading>(),
      isA<ConverterLoaded>()
          .having((s) => s.isStale, 'isStale', true)
          .having((s) => s.result, 'result', 150.0),
    ],
  );

  blocTest<ConverterBloc, ConverterState>(
    'TRY seçilebilir — gram_altin→TRY = miktar × gram.sell (1×6000/1=6000)',
    build: build,
    act: (bloc) async {
      await seedPrices();
      bloc.add(const ConverterSubscriptionRequested());
      await Future<void>.delayed(const Duration(milliseconds: 60));
      bloc.add(
        const ConverterToAssetChanged(assetId: ConverterBloc.tryAssetId),
      );
      await Future<void>.delayed(const Duration(milliseconds: 20));
    },
    expect: () => [
      isA<ConverterLoading>(),
      isA<ConverterLoaded>().having((s) => s.result, 'result', 150.0),
      isA<ConverterLoaded>()
          .having((s) => s.toAssetId, 'to', ConverterBloc.tryAssetId)
          .having((s) => s.result, 'result', 6000.0)
          .having((s) => s.isStale, 'TRY bayatlamaz', false),
    ],
  );
}
