import 'package:flutter/foundation.dart';

import '../network/price_api_client.dart';
import 'app_version.dart';

/// Zorunlu-güncelleme kontrolünün sonucu.
class UpdateDecision {
  /// Kullanıcının uygulamayı güncellemesi zorunlu mu (mevcut sürüm, sunucunun
  /// bildirdiği en düşük sürümün altında).
  final bool updateRequired;

  const UpdateDecision({required this.updateRequired});

  static const none = UpdateDecision(updateRequired: false);
}

/// Uygulamanın hâlâ desteklenip desteklenmediğini denetler.
///
/// Sürüm bilgisi ayrı bir uçtan değil, zaten yapılan fiyat isteğinin
/// yanıtından (`meta.minAppVersion`) okunur — ek network maliyeti minimum.
/// Kontrol **fail-open**'dır: herhangi bir hata (offline, alan yok, parse)
/// halinde ASLA engellemez.
abstract class UpdateService {
  /// [currentVersion] cihazdaki sürüm (ör. "1.0.0"). Karşılaştırılıp karar
  /// döner. Hata/eksik veride [UpdateDecision.none].
  Future<UpdateDecision> check(String currentVersion);
}

class UpdateServiceImpl implements UpdateService {
  final PriceApiClient _api;

  UpdateServiceImpl(this._api);

  @override
  Future<UpdateDecision> check(String currentVersion) async {
    try {
      final response = await _api.fetchToday();
      final minVersion = response.meta.minAppVersion;
      if (minVersion == null || minVersion.isEmpty) return UpdateDecision.none;
      return UpdateDecision(
        updateRequired: AppVersion.isBelow(currentVersion, minVersion),
      );
    } catch (e) {
      // Fail-open: sürüm kontrolü hiçbir koşulda uygulamayı kilitlemez.
      if (kDebugMode) debugPrint('UpdateService.check hatası: $e');
      return UpdateDecision.none;
    }
  }
}
