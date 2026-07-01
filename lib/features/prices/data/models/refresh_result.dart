import '../../../../core/network/models/truncgil_exception.dart';

/// [PriceRepository.refresh] sonucu — sessiz yutma yerine tipli dönüş.
///
/// Ağ hatası [RefreshFailure] ile bildirilir ama DB'deki mevcut veri
/// BOZULMAZ (offline-first): eski veri stale olarak ekranda kalır.
sealed class RefreshResult {
  const RefreshResult();
}

/// Ağdan veri çekildi ve DB'ye yazıldı. [updatedCount] yazılan varlık sayısı.
class RefreshSuccess extends RefreshResult {
  final int updatedCount;
  const RefreshSuccess(this.updatedCount);
}

/// Ağ/parse hatası — DB'deki mevcut veri korundu.
class RefreshFailure extends RefreshResult {
  final TruncgilApiException error;
  const RefreshFailure(this.error);
}

/// Zaten süren bir refresh vardı; yenisi başlatılmadı (pull-to-refresh spam guard).
class RefreshSkipped extends RefreshResult {
  const RefreshSkipped();
}
