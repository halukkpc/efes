import 'dart:async';

import 'package:efes/core/database/database.dart';
import 'package:efes/core/network/models/truncgil_response.dart';
import 'package:efes/core/network/price_api_client.dart';
import 'package:efes/features/prices/data/models/price_with_status.dart';
import 'package:efes/features/prices/data/models/refresh_result.dart';
import 'package:efes/features/prices/data/price_repository.dart';

/// [PriceRepository]'nin gerçek API'ye hiç ihtiyaç duymayan sahte istemcisi
/// — [FakePriceRepository] refresh/watchPrices'ı zaten override ettiği için
/// bu hiç çağrılmaz, yalnızca constructor'ın istediği tipi karşılar.
class _UnusedApiClient implements PriceApiClient {
  @override
  Future<TruncgilResponse> fetchToday() =>
      throw UnimplementedError('FakePriceRepository bunu hiç çağırmamalı');
}

/// PriceRepository'yi override eden sahte — network/DB/timer yok, deterministik.
///
/// super constructor gerçek [PriceQuotesDao] ister; test'in in-memory DB'sindeki
/// dao geçilir ama watchPrices/refresh override edildiği için hiç sorgulanmaz.
/// DB'nin yaşam döngüsü test'e aittir (bu sahte kapatmaz).
class FakePriceRepository extends PriceRepository {
  FakePriceRepository(PriceQuotesDao dao)
    : super(dao: dao, api: _UnusedApiClient());

  final _controller = StreamController<List<PriceWithStatus>>.broadcast();

  RefreshResult refreshResult = const RefreshSuccess(0);
  int startAutoRefreshCalls = 0;
  int stopAutoRefreshCalls = 0;

  /// Test içinden stream'e yeni veri iter.
  void pushPrices(List<PriceWithStatus> prices) => _controller.add(prices);

  @override
  Stream<List<PriceWithStatus>> watchPrices() => _controller.stream;

  /// Arka plan tazeleme sonuç akışı — test bunun üzerinden auto-outcome iter.
  final _outcomeController = StreamController<RefreshResult>.broadcast();

  /// Test içinden arka plan (auto-refresh) sonucu iter.
  void pushOutcome(RefreshResult result) => _outcomeController.add(result);

  @override
  Stream<RefreshResult> get refreshOutcomes => _outcomeController.stream;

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

  @override
  Future<void> dispose() async {
    await _controller.close();
    await _outcomeController.close();
  }
}
