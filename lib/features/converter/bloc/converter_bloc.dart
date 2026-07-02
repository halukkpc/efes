import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/database/database.dart';
import '../../../shared/mock/asset_category.dart';

part 'converter_event.dart';
part 'converter_state.dart';

/// Varsayılan seçim — seed'de her ikisi de mevcut.
const _kDefaultFrom = 'gram_altin';
const _kDefaultTo = 'usd_try';
const _kDefaultInput = '1';

/// Çevirici BLoC'u — her şey TRY pivot üzerinden, tek yön `sell` ile dönüştürülür.
///
/// `result = (amount × fromQuote.sell) / toQuote.sell`. TRY doğrudan bir asset
/// değil; USD→EUR bile (USD.sell × miktar) / EUR.sell olarak TRY üzerinden akar.
/// Bloc bağımsız: PricesBloc/Repository yok, doğrudan [PriceQuotesDao.watchAll].
class ConverterBloc extends Bloc<ConverterEvent, ConverterState> {
  final AssetsDao _assetsDao;
  final PriceQuotesDao _priceQuotesDao;

  StreamSubscription<List<PriceQuote>>? _pricesSub;

  /// Fiyat verisinin bayat sayıldığı eşik (CLAUDE.md: >2dk → stale).
  static const staleThreshold = Duration(minutes: 2);

  /// Seçilebilir TRY — DB'de asset değil; fiyatlar TRY cinsinden olduğundan
  /// "sell" karşılığı 1.0 (pivot). Picker/alan bu sentetik varlığı gösterir.
  static const tryAssetId = 'try';
  static const _tryAsset = Asset(
    id: tryAssetId,
    name: AppStrings.converterTryName,
    shortName: AppStrings.converterTryShort,
    category: AssetCategory.currency,
    unit: '₺',
    sortOrder: -1,
    isFavorite: false,
  );

  List<Asset> _assets = const [];
  Map<String, PriceQuote> _quotes = const {};
  String _from = _kDefaultFrom;
  String _to = _kDefaultTo;
  String _rawInput = _kDefaultInput;

  // Named initializing-formal: dış argüman adları alt çizgisiz olur
  // (assetsDao:, priceQuotesDao:) — DI/testler böyle çağırır.
  ConverterBloc({required this._assetsDao, required this._priceQuotesDao})
    : super(const ConverterInitial()) {
    on<ConverterSubscriptionRequested>(_onSubscriptionRequested);
    on<_ConverterPricesUpdated>(_onPricesUpdated);
    on<_ConverterFailed>(_onFailed);
    on<ConverterAmountChanged>(_onAmountChanged);
    on<ConverterFromAssetChanged>(_onFromChanged);
    on<ConverterToAssetChanged>(_onToChanged);
    on<ConverterSwapped>(_onSwapped);
  }

  Future<void> _onSubscriptionRequested(
    ConverterSubscriptionRequested event,
    Emitter<ConverterState> emit,
  ) async {
    emit(const ConverterLoading());
    try {
      // TRY'yi başa ekle — çeviride seçilebilsin (DB'de yok).
      _assets = [_tryAsset, ...await _assetsDao.getAll()];
    } catch (e) {
      emit(ConverterError(message: e.toString()));
      return;
    }

    await _pricesSub?.cancel();
    _pricesSub = _priceQuotesDao.watchAll().listen((quotes) {
      _quotes = {for (final q in quotes) q.assetId: q};
      add(const _ConverterPricesUpdated());
    }, onError: (Object e) => add(_ConverterFailed(e.toString())));
  }

  void _onPricesUpdated(
    _ConverterPricesUpdated event,
    Emitter<ConverterState> emit,
  ) {
    emit(_compute());
  }

  void _onFailed(_ConverterFailed event, Emitter<ConverterState> emit) {
    emit(ConverterError(message: event.message));
  }

  void _onAmountChanged(
    ConverterAmountChanged event,
    Emitter<ConverterState> emit,
  ) {
    _rawInput = event.rawInput;
    emit(_compute());
  }

  void _onFromChanged(
    ConverterFromAssetChanged event,
    Emitter<ConverterState> emit,
  ) {
    // Collision → auto-swap: aynı asset seçilirse hedef eski kaynağa kayar.
    if (event.assetId == _to) _to = _from;
    _from = event.assetId;
    emit(_compute());
  }

  void _onToChanged(
    ConverterToAssetChanged event,
    Emitter<ConverterState> emit,
  ) {
    if (event.assetId == _from) _from = _to;
    _to = event.assetId;
    emit(_compute());
  }

  void _onSwapped(ConverterSwapped event, Emitter<ConverterState> emit) {
    final tmp = _from;
    _from = _to;
    _to = tmp;
    // rawInput korunur — yön değişir, kullanıcının girdiği sayı sabit kalır.
    emit(_compute());
  }

  /// Bir varlığın TRY cinsinden satış karşılığı. TRY için 1.0 (pivot),
  /// diğerleri için quote.sell (fiyat yoksa null).
  double? _sellOf(String id) => id == tryAssetId ? 1.0 : _quotes[id]?.sell;

  ConverterLoaded _compute() {
    final amount = double.tryParse(_rawInput.trim().replaceAll(',', '.'));
    final fromSell = _sellOf(_from);
    final toSell = _sellOf(_to);

    double? result;
    if (amount != null && fromSell != null && toSell != null && toSell != 0) {
      result = (amount * fromSell) / toSell;
    }

    final now = DateTime.now();
    bool isStale(String id) {
      if (id == tryAssetId) return false; // TRY bayatlamaz
      final q = _quotes[id];
      return q != null && now.difference(q.updatedAt) > staleThreshold;
    }

    return ConverterLoaded(
      assets: _assets,
      priceMap: _quotes,
      fromAssetId: _from,
      toAssetId: _to,
      rawInput: _rawInput,
      result: result,
      isStale: isStale(_from) || isStale(_to),
    );
  }

  @override
  Future<void> close() async {
    await _pricesSub?.cancel();
    return super.close();
  }
}
