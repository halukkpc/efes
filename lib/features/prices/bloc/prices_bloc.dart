import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/models/price_with_status.dart';
import '../data/models/refresh_result.dart';
import '../data/price_repository.dart';

part 'prices_event.dart';
part 'prices_state.dart';

/// Fiyatlar ekranının BLoC'u — [PriceRepository]'yi tüketir.
///
/// - Abonelik [PricesSubscriptionRequested] ile açılır: stream'e bağlanır +
///   arka plan tazeleme başlar.
/// - DB/stream her güncellendiğinde [PricesLoaded] yenilenir.
/// - Ağ hatası offline-first: DB'de veri varsa sessiz geçilir, yoksa
///   [PricesError].
class PricesBloc extends Bloc<PricesEvent, PricesState> {
  final PriceRepository _repository;
  StreamSubscription<List<PriceWithStatus>>? _pricesSub;

  PricesBloc(this._repository) : super(const PricesInitial()) {
    on<PricesSubscriptionRequested>(_onSubscriptionRequested);
    on<PricesRefreshRequested>(_onRefreshRequested);
    on<_PricesUpdated>(_onUpdated);
  }

  Future<void> _onSubscriptionRequested(
    PricesSubscriptionRequested event,
    Emitter<PricesState> emit,
  ) async {
    emit(const PricesLoading());
    _repository.startAutoRefresh();
    await _pricesSub?.cancel();
    _pricesSub = _repository.watchPrices().listen(
          (prices) => add(_PricesUpdated(prices)),
        );
  }

  void _onUpdated(_PricesUpdated event, Emitter<PricesState> emit) {
    final s = state;
    // isRefreshing'e dokunma — onu refresh handler yönetir.
    if (s is PricesLoaded) {
      emit(s.copyWith(prices: event.prices));
    } else {
      emit(PricesLoaded(prices: event.prices));
    }
  }

  Future<void> _onRefreshRequested(
    PricesRefreshRequested event,
    Emitter<PricesState> emit,
  ) async {
    final s = state;
    if (s is PricesLoaded) {
      emit(s.copyWith(isRefreshing: true));
    }

    final result = await _repository.refresh();
    final cur = state;
    switch (result) {
      // Başarı/atlanma: stream yeni veriyi zaten getirecek, sadece göstergeyi in.
      case RefreshSuccess() || RefreshSkipped():
        if (cur is PricesLoaded) emit(cur.copyWith(isRefreshing: false));
      // Hata: DB'de veri varsa sessiz fail (offline-first), yoksa hata göster.
      case RefreshFailure(:final error):
        if (cur is PricesLoaded) {
          emit(cur.copyWith(isRefreshing: false));
        } else {
          emit(PricesError(message: error.message));
        }
    }
  }

  @override
  Future<void> close() async {
    await _pricesSub?.cancel();
    _repository.stopAutoRefresh();
    return super.close();
  }
}
