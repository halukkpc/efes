// PricesBloc testi — bloc_test + el yazımı sahte repository (mocktail yok).
// flutter test test/prices_bloc_test.dart

import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:efes/core/database/database.dart';
import 'package:efes/core/network/models/truncgil_exception.dart';
import 'package:efes/core/network/truncgil_api_client.dart';
import 'package:efes/features/prices/bloc/prices_bloc.dart';
import 'package:efes/features/prices/data/models/price_with_status.dart';
import 'package:efes/features/prices/data/models/refresh_result.dart';
import 'package:efes/features/prices/data/price_repository.dart';
import 'package:efes/shared/mock/price_direction.dart';

/// PriceRepository'yi override eden sahte — network/DB'ye gitmez, deterministik.
/// super constructor için gerçek DAO gerektiğinden in-memory DB tutar ama
/// watchPrices/refresh override edildiği için o DB hiç sorgulanmaz.
class _FakeRepo extends PriceRepository {
  _FakeRepo._(AppDatabase db)
      : _db = db,
        super(dao: db.priceQuotesDao, api: TruncgilApiClient());

  factory _FakeRepo() => _FakeRepo._(AppDatabase(NativeDatabase.memory()));

  final AppDatabase _db;
  final _controller = StreamController<List<PriceWithStatus>>.broadcast();

  RefreshResult refreshResult = const RefreshSuccess(1);
  int startAutoRefreshCalls = 0;
  int stopAutoRefreshCalls = 0;

  /// Test içinden stream'e yeni veri iter.
  void pushPrices(List<PriceWithStatus> prices) => _controller.add(prices);

  @override
  Stream<List<PriceWithStatus>> watchPrices() => _controller.stream;

  @override
  Future<RefreshResult> refresh() async => refreshResult;

  @override
  void startAutoRefresh({Duration interval = const Duration(seconds: 15)}) {
    startAutoRefreshCalls++;
  }

  @override
  void stopAutoRefresh() {
    stopAutoRefreshCalls++;
  }

  Future<void> disposeFake() async {
    await _controller.close();
    await _db.close();
  }
}

PriceWithStatus _samplePrice({bool isStale = false}) => PriceWithStatus(
      quote: PriceQuote(
        assetId: 'usd_try',
        buy: 46.5,
        sell: 46.6,
        changePercent: 0.3,
        changeDirection: PriceDirection.up,
        updatedAt: DateTime(2026, 7, 1, 12),
        source: 'truncgil',
      ),
      isStale: isStale,
    );

void main() {
  late _FakeRepo fakeRepo;

  setUp(() => fakeRepo = _FakeRepo());
  tearDown(() => fakeRepo.disposeFake());

  blocTest<PricesBloc, PricesState>(
    'SubscriptionRequested → PricesLoading, sonra ilk veride PricesLoaded',
    build: () => PricesBloc(fakeRepo),
    act: (bloc) async {
      bloc.add(const PricesSubscriptionRequested());
      // Handler'ın stream'e abone olmasına izin ver, sonra veri it.
      await Future<void>.delayed(const Duration(milliseconds: 10));
      fakeRepo.pushPrices([_samplePrice()]);
    },
    expect: () => [
      isA<PricesLoading>(),
      isA<PricesLoaded>()
          .having((s) => s.prices.length, 'prices.length', 1)
          .having((s) => s.isRefreshing, 'isRefreshing', false),
    ],
    verify: (_) => expect(fakeRepo.startAutoRefreshCalls, 1),
  );

  blocTest<PricesBloc, PricesState>(
    'RefreshRequested → isRefreshing true, sonra false',
    build: () => PricesBloc(fakeRepo),
    seed: () => PricesLoaded(prices: [_samplePrice()]),
    act: (bloc) => bloc.add(const PricesRefreshRequested()),
    expect: () => [
      isA<PricesLoaded>().having((s) => s.isRefreshing, 'isRefreshing', true),
      isA<PricesLoaded>().having((s) => s.isRefreshing, 'isRefreshing', false),
    ],
  );

  blocTest<PricesBloc, PricesState>(
    'RefreshFailure + DB verisi varken PricesLoaded korunur (offline-first)',
    build: () {
      fakeRepo.refreshResult =
          const RefreshFailure(TruncgilApiException('İnternet bağlantısı yok'));
      return PricesBloc(fakeRepo);
    },
    seed: () => PricesLoaded(prices: [_samplePrice()]),
    act: (bloc) => bloc.add(const PricesRefreshRequested()),
    expect: () => [
      isA<PricesLoaded>().having((s) => s.isRefreshing, 'isRefreshing', true),
      isA<PricesLoaded>().having((s) => s.isRefreshing, 'isRefreshing', false),
    ],
  );

  blocTest<PricesBloc, PricesState>(
    'RefreshFailure + veri yokken PricesError',
    build: () {
      fakeRepo.refreshResult =
          const RefreshFailure(TruncgilApiException('İnternet bağlantısı yok'));
      return PricesBloc(fakeRepo);
    },
    // seed yok — state PricesInitial (gösterecek veri yok).
    act: (bloc) => bloc.add(const PricesRefreshRequested()),
    expect: () => [
      isA<PricesError>()
          .having((s) => s.message, 'message', 'İnternet bağlantısı yok'),
    ],
  );

  test('close() aboneliği iptal eder ve stopAutoRefresh çağırır', () async {
    final bloc = PricesBloc(fakeRepo);
    bloc.add(const PricesSubscriptionRequested());
    await Future<void>.delayed(const Duration(milliseconds: 10));
    expect(fakeRepo.startAutoRefreshCalls, 1);

    await bloc.close();
    expect(fakeRepo.stopAutoRefreshCalls, 1);
  });
}
