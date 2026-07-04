part of 'portfolio_bloc.dart';

sealed class PortfolioState extends Equatable {
  const PortfolioState();

  @override
  List<Object?> get props => [];
}

final class PortfolioInitial extends PortfolioState {
  const PortfolioInitial();
}

final class PortfolioLoading extends PortfolioState {
  const PortfolioLoading();
}

/// Hesaplanmış portföy — toplamlar Bloc'ta hesaplanıp taşınır.
final class PortfolioLoaded extends PortfolioState {
  final List<Asset> assets;
  final List<PortfolioItem> items;
  final Map<String, PriceQuote> priceMap;

  /// Σ(item.amount × anlık satış fiyatı)
  final double totalValueTry;

  /// Σ(item.amount × item.avgCostTry)
  final double totalCostTry;

  /// Bu sprintte toplam kâr/zarar = totalValueTry − totalCostTry.
  /// (Günlük değişim değil; API önceki gün kapanışı vermiyor.)
  final double todayChangeTry;

  const PortfolioLoaded({
    required this.assets,
    required this.items,
    required this.priceMap,
    required this.totalValueTry,
    required this.totalCostTry,
    required this.todayChangeTry,
  });

  @override
  List<Object?> get props => [
    assets,
    items,
    priceMap,
    totalValueTry,
    totalCostTry,
    todayChangeTry,
  ];
}

final class PortfolioError extends PortfolioState {
  final String message;

  const PortfolioError({required this.message});

  @override
  List<Object?> get props => [message];
}
