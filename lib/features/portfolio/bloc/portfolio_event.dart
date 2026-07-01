part of 'portfolio_bloc.dart';

sealed class PortfolioEvent extends Equatable {
  const PortfolioEvent();

  @override
  List<Object?> get props => [];
}

/// Items + prices stream'lerine abone ol ve hesaplamaya başla.
final class PortfolioSubscriptionRequested extends PortfolioEvent {
  const PortfolioSubscriptionRequested();
}

/// Items ya da prices stream'i değişti — internal köprü.
final class _PortfolioDataChanged extends PortfolioEvent {
  const _PortfolioDataChanged();
}

/// Bir stream hata verdi — internal.
final class _PortfolioFailed extends PortfolioEvent {
  final String message;

  const _PortfolioFailed(this.message);

  @override
  List<Object?> get props => [message];
}
