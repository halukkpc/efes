// PricesBloc testi — bloc_test + ortak sahte repository + in-memory assets.
// flutter test test/prices_bloc_test.dart

import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:efes/core/constants/app_strings.dart';
import 'package:efes/core/database/database.dart';
import 'package:efes/core/network/connectivity_service.dart';
import 'package:efes/core/network/models/truncgil_exception.dart';
import 'package:efes/features/prices/bloc/prices_bloc.dart';
import 'package:efes/features/prices/data/models/price_with_status.dart';
import 'package:efes/features/prices/data/models/refresh_result.dart';
import 'package:efes/shared/mock/price_direction.dart';

import 'helpers/fake_price_repository.dart';

/// Bağlantı durum-değişim akışını test içinden kontrol edilebilir kılan sahte.
class _FakeConnectivity implements ConnectivityService {
  final _controller = StreamController<bool>.broadcast();

  void emitStatus({required bool online}) => _controller.add(online);

  @override
  Stream<bool> get onStatusChanged => _controller.stream;

  @override
  Future<bool> hasConnection() async => true;

  Future<void> dispose() => _controller.close();
}

PriceWithStatus _samplePrice({bool isStale = false}) => PriceWithStatus(
  quote: PriceQuote(
    assetId: 'ceyrek',
    buy: 6200.0,
    sell: 6205.0,
    changePercent: 0.3,
    changeDirection: PriceDirection.up,
    updatedAt: DateTime(2026, 7, 1, 12),
    source: 'altinapi',
  ),
  isStale: isStale,
);

void main() {
  late AppDatabase db;
  late FakePriceRepository fakeRepo;
  late _FakeConnectivity fakeConn;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    await db.assetsDao.seedIfEmpty(kSeedAssets);
    fakeRepo = FakePriceRepository(db.priceQuotesDao);
    fakeConn = _FakeConnectivity();
  });

  tearDown(() async {
    await fakeConn.dispose();
    await fakeRepo.dispose();
    await db.close();
  });

  blocTest<PricesBloc, PricesState>(
    'SubscriptionRequested → PricesLoading, sonra ilk veride PricesLoaded (assets dolu)',
    build: () => PricesBloc(fakeRepo, db.assetsDao),
    act: (bloc) async {
      bloc.add(const PricesSubscriptionRequested());
      // Handler assets'i yükleyip stream'e abone olsun, sonra veri it.
      await Future<void>.delayed(const Duration(milliseconds: 10));
      fakeRepo.pushPrices([_samplePrice()]);
    },
    expect: () => [
      isA<PricesLoading>(),
      isA<PricesLoaded>()
          .having((s) => s.prices.length, 'prices.length', 1)
          .having((s) => s.assets.length, 'assets.length', 6)
          .having((s) => s.isRefreshing, 'isRefreshing', false),
    ],
    verify: (_) => expect(fakeRepo.startAutoRefreshCalls, 1),
  );

  blocTest<PricesBloc, PricesState>(
    'FavoriteToggled → varlık favori olur ve listede başa gelir',
    build: () => PricesBloc(fakeRepo, db.assetsDao),
    act: (bloc) async {
      bloc.add(const PricesSubscriptionRequested());
      await Future<void>.delayed(const Duration(milliseconds: 10));
      fakeRepo.pushPrices([_samplePrice()]);
      await Future<void>.delayed(const Duration(milliseconds: 10));
      // tam (sortOrder 3) favorilenince listenin en başına gelmeli.
      bloc.add(const PricesFavoriteToggled('tam'));
      await Future<void>.delayed(const Duration(milliseconds: 20));
    },
    expect: () => [
      isA<PricesLoading>(),
      isA<PricesLoaded>().having((s) => s.assets.length, 'assets', 6),
      isA<PricesLoaded>()
          .having((s) => s.assets.first.id, 'ilk varlık', 'tam')
          .having((s) => s.assets.first.isFavorite, 'favori', true),
    ],
  );

  blocTest<PricesBloc, PricesState>(
    'RefreshRequested → isRefreshing true, sonra false',
    build: () => PricesBloc(fakeRepo, db.assetsDao),
    seed: () => PricesLoaded(prices: [_samplePrice()], assets: const []),
    act: (bloc) => bloc.add(const PricesRefreshRequested()),
    expect: () => [
      isA<PricesLoaded>().having((s) => s.isRefreshing, 'isRefreshing', true),
      isA<PricesLoaded>().having((s) => s.isRefreshing, 'isRefreshing', false),
    ],
  );

  blocTest<PricesBloc, PricesState>(
    'RefreshFailure + DB verisi varken PricesLoaded korunur (offline-first)',
    build: () {
      fakeRepo.refreshResult = const RefreshFailure(
        TruncgilApiException('İnternet bağlantısı yok'),
      );
      return PricesBloc(fakeRepo, db.assetsDao);
    },
    seed: () => PricesLoaded(prices: [_samplePrice()], assets: const []),
    act: (bloc) => bloc.add(const PricesRefreshRequested()),
    expect: () => [
      isA<PricesLoaded>().having((s) => s.isRefreshing, 'isRefreshing', true),
      isA<PricesLoaded>().having((s) => s.isRefreshing, 'isRefreshing', false),
    ],
  );

  blocTest<PricesBloc, PricesState>(
    'RefreshNoConnection + veri yokken ConnectionFailure',
    build: () {
      fakeRepo.refreshResult = const RefreshNoConnection();
      return PricesBloc(fakeRepo, db.assetsDao);
    },
    // seed yok — gösterecek veri yok → özel bağlantı ekranı.
    act: (bloc) => bloc.add(const PricesRefreshRequested()),
    expect: () => [isA<ConnectionFailure>()],
  );

  blocTest<PricesBloc, PricesState>(
    'RefreshNoConnection + DB verisi varken PricesLoaded korunur + offline',
    build: () {
      fakeRepo.refreshResult = const RefreshNoConnection();
      return PricesBloc(fakeRepo, db.assetsDao);
    },
    seed: () => PricesLoaded(prices: [_samplePrice()], assets: const []),
    act: (bloc) => bloc.add(const PricesRefreshRequested()),
    expect: () => [
      isA<PricesLoaded>().having((s) => s.isRefreshing, 'isRefreshing', true),
      isA<PricesLoaded>()
          .having((s) => s.isRefreshing, 'isRefreshing', false)
          .having((s) => s.connection, 'connection', PricesConnection.offline),
    ],
  );

  blocTest<PricesBloc, PricesState>(
    'RefreshFailure + DB verisi varken kaynak-erişilemez şeridi (offline değil)',
    build: () {
      fakeRepo.refreshResult = const RefreshFailure(
        TruncgilApiException('500 sunucu hatası'),
      );
      return PricesBloc(fakeRepo, db.assetsDao);
    },
    seed: () => PricesLoaded(prices: [_samplePrice()], assets: const []),
    act: (bloc) => bloc.add(const PricesRefreshRequested()),
    expect: () => [
      isA<PricesLoaded>().having((s) => s.isRefreshing, 'isRefreshing', true),
      isA<PricesLoaded>()
          .having((s) => s.isRefreshing, 'isRefreshing', false)
          .having(
            (s) => s.connection,
            'connection',
            PricesConnection.sourceUnavailable,
          ),
    ],
  );

  blocTest<PricesBloc, PricesState>(
    'RefreshSuccess connection bayrağını temizler (bağlantı geri geldi)',
    build: () {
      fakeRepo.refreshResult = const RefreshSuccess(1);
      return PricesBloc(fakeRepo, db.assetsDao);
    },
    seed: () => PricesLoaded(
      prices: [_samplePrice()],
      assets: const [],
      connection: PricesConnection.offline,
    ),
    act: (bloc) => bloc.add(const PricesRefreshRequested()),
    expect: () => [
      isA<PricesLoaded>().having(
        (s) => s.connection,
        'connection',
        PricesConnection.offline,
      ),
      isA<PricesLoaded>().having(
        (s) => s.connection,
        'connection',
        PricesConnection.ok,
      ),
    ],
  );

  blocTest<PricesBloc, PricesState>(
    'bağlantı arayüzü düşünce debounce sonrası offline (fiyat korunur)',
    build: () => PricesBloc(fakeRepo, db.assetsDao, connectivity: fakeConn),
    act: (bloc) async {
      bloc.add(const PricesSubscriptionRequested());
      await Future<void>.delayed(const Duration(milliseconds: 10));
      fakeRepo.pushPrices([_samplePrice()]); // → PricesLoaded
      await Future<void>.delayed(const Duration(milliseconds: 10));
      fakeConn.emitStatus(online: false); // arayüz düştü
      // Debounce (2 sn) dolsun.
      await Future<void>.delayed(const Duration(milliseconds: 2200));
    },
    expect: () => [
      isA<PricesLoading>(),
      isA<PricesLoaded>().having(
        (s) => s.connection,
        'connection',
        PricesConnection.ok,
      ),
      isA<PricesLoaded>().having(
        (s) => s.connection,
        'connection',
        PricesConnection.offline,
      ),
    ],
  );

  blocTest<PricesBloc, PricesState>(
    'arka plan (auto) kaynak hatası → sourceUnavailable, isRefreshing tetiklemez',
    build: () => PricesBloc(fakeRepo, db.assetsDao),
    act: (bloc) async {
      bloc.add(const PricesSubscriptionRequested());
      await Future<void>.delayed(const Duration(milliseconds: 10));
      fakeRepo.pushPrices([_samplePrice()]); // → PricesLoaded
      await Future<void>.delayed(const Duration(milliseconds: 10));
      fakeRepo.pushOutcome(
        const RefreshFailure(TruncgilApiException('kaynak yok')),
      );
      await Future<void>.delayed(const Duration(milliseconds: 10));
    },
    expect: () => [
      isA<PricesLoading>(),
      isA<PricesLoaded>().having(
        (s) => s.connection,
        'connection',
        PricesConnection.ok,
      ),
      isA<PricesLoaded>()
          .having((s) => s.isRefreshing, 'isRefreshing', false)
          .having(
            (s) => s.connection,
            'connection',
            PricesConnection.sourceUnavailable,
          ),
    ],
  );

  blocTest<PricesBloc, PricesState>(
    'RefreshFailure + veri yokken PricesError (kaynak mesajı)',
    build: () {
      fakeRepo.refreshResult = const RefreshFailure(
        TruncgilApiException('500 sunucu hatası'),
      );
      return PricesBloc(fakeRepo, db.assetsDao);
    },
    // seed yok — state PricesInitial (gösterecek veri yok).
    act: (bloc) => bloc.add(const PricesRefreshRequested()),
    expect: () => [
      isA<PricesError>().having(
        (s) => s.message,
        'message',
        AppStrings.pricesErrorSourceBody,
      ),
    ],
  );

  test('close() aboneliği iptal eder ve stopAutoRefresh çağırır', () async {
    final bloc = PricesBloc(fakeRepo, db.assetsDao);
    bloc.add(const PricesSubscriptionRequested());
    await Future<void>.delayed(const Duration(milliseconds: 10));
    expect(fakeRepo.startAutoRefreshCalls, 1);

    await bloc.close();
    expect(fakeRepo.stopAutoRefreshCalls, 1);
  });
}
