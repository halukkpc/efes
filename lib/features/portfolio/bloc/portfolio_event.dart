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

/// Portföye yeni kalem ekle. addedAt Bloc'ta DateTime.now() ile atanır.
/// Emit yok — insert sonrası Drift stream'i _PortfolioDataChanged'i tetikler.
final class PortfolioItemAdded extends PortfolioEvent {
  final String assetId;
  final double amount;
  final double avgCostTry;

  const PortfolioItemAdded({
    required this.assetId,
    required this.amount,
    required this.avgCostTry,
  });

  @override
  List<Object?> get props => [assetId, amount, avgCostTry];
}

/// Mevcut kalemin miktar + ortalama maliyetini güncelle.
/// assetId/addedAt değişmez (kısmi companion → korunur).
final class PortfolioItemUpdated extends PortfolioEvent {
  final int id;
  final double amount;
  final double avgCostTry;

  const PortfolioItemUpdated({
    required this.id,
    required this.amount,
    required this.avgCostTry,
  });

  @override
  List<Object?> get props => [id, amount, avgCostTry];
}

/// Kalemi sil. Geri alma UI tarafında (SnackBar) yeni bir Added ile yapılır.
final class PortfolioItemDeleted extends PortfolioEvent {
  final int id;

  const PortfolioItemDeleted({required this.id});

  @override
  List<Object?> get props => [id];
}
