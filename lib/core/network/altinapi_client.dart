import 'package:dio/dio.dart';

import '../constants/api_config.dart';
import 'dio_client.dart';
import 'models/truncgil_exception.dart';
import 'models/truncgil_quote.dart';
import 'models/truncgil_response.dart';
import 'price_api_client.dart';

/// altinapi.com'dan — Efes'in kendi Cloudflare Worker'ı (efes-price-proxy)
/// üzerinden — fiyat çeker. Worker vendor API key'ini gizler, isteği kısa
/// süreliğine cache'ler (bkz. worker kodu) böylece binlerce kullanıcı olsa
/// bile altinapi'ye giden gerçek istek sayısı rate limit'i zorlamaz.
///
/// Tek kaynak: Truncgil'e hiç istek gitmez. Bunun sonucu: altinapi'nin
/// karşılığı olmayan kalemler (İkibuçuk, Beşli, işçilikli Gram Altın)
/// uygulamadan tamamen kaldırıldı (bkz. kRemovedGoldAssetIdsV9,
/// kRemovedGoldAssetIdsV10).
///
/// Worker ayrıca her gece yarısı (00:00 İstanbul) o anki fiyatı "günün
/// açılışı" olarak Cloudflare KV'ye kaydedip her yanıta `openBid`/`openAsk`
/// olarak ekliyor (bkz. worker kodu) — altinapi'nin kendisi günlük %
/// değişim vermediğinden PriceRepository bu açılışa göre kendisi hesaplıyor.
///
/// 'ALTIN' sembolü Has Altın'a (24 ayar, 995 milyem) karşılık gelir — canlı
/// karşılaştırmayla doğrulandı (Harem Altın'ın HAS ALTIN satırıyla birebir
/// eşleşiyor, GRAM ALTIN satırıyla değil).
///
/// `TruncgilResponse`/`TruncgilQuote` isimleri tarihsel — [PriceApiClient]
/// arayüzünün ortak veri şekli olarak kaldı, Truncgil'e bağımlılık anlamına
/// gelmiyor.
class AltinApiClient implements PriceApiClient {
  /// altinapi sembolü → uygulama içi eski (Truncgil'den kalma) key
  /// isimlendirmesi. asset_id_map.dart bu key'ler üzerinden assetId'ye eşler;
  /// yeniden yazmak yerine aynı isimlendirme korunuyor.
  static const _symbolToLegacyKey = <String, String>{
    'ALTIN': 'HAS', // Has Altın (24 ayar) — bkz. sınıf dokümantasyonu.
    'CEYREK_YENI': 'CEYREKALTIN',
    'YARIM_YENI': 'YARIMALTIN',
    'TEK_YENI': 'TAMALTIN',
    'ATA_YENI': 'ATAALTIN',
    'USDTRY': 'USD',
    'EURTRY': 'EUR',
    'GBPTRY': 'GBP',
    'GUMTRY': 'GUMUS',
    'XAUUSD': 'XAUUSD',
    'AYAR22': 'AYAR22',
  };

  final Dio _dio;

  AltinApiClient({Dio? dio}) : _dio = dio ?? DioClient.instance;

  @override
  Future<TruncgilResponse> fetchToday() async {
    final rates = <String, TruncgilQuote>{};
    String? minAppVersion;
    // Sunucunun (altinapi) kendi bildirdiği veri zamanı/tazelik durumu —
    // eksik/parse edilemezse aşağıda DateTime.now()/false'a düşülür.
    DateTime? sourceUpdatedAt;
    var sourceStale = false;

    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '${ApiConfig.workerBaseUrl}/prices',
      );
      final data = response.data;
      if (data == null) throw const TruncgilApiException('Boş yanıt gövdesi');

      // Zorunlu-güncelleme için worker'ın (varsa) bildirdiği en düşük sürüm.
      minAppVersion = data['minAppVersion'] as String?;

      // altinapi'nin KENDİ bildirdiği veri yaşı — worker bunu aynen geçiriyor.
      // Kullanılmasının sebebi: istemcinin fetch anını değil, verinin gerçek
      // yaşını yansıtmak ("yanlış fiyat gösterme" prensibi). Yoksa/parse
      // edilemezse aşağıda DateTime.now() geri düşer.
      final updatedAtRaw = data['updatedAt'] as String?;
      if (updatedAtRaw != null) {
        sourceUpdatedAt = DateTime.tryParse(updatedAtRaw);
      }
      sourceStale = data['stale'] as bool? ?? false;

      final list = data['data'];
      if (list is List) {
        for (final entry in list) {
          if (entry is! Map<String, dynamic>) continue;
          final legacyKey = _symbolToLegacyKey[entry['symbol'] as String?];
          if (legacyKey == null) continue; // eşlenmemiş sembol, atla
          final bid = (entry['bid'] as num?)?.toDouble();
          final ask = (entry['ask'] as num?)?.toDouble();
          if (bid == null || ask == null) continue;
          rates[legacyKey] = TruncgilQuote(
            buying: bid,
            selling: ask,
            openBuying: (entry['openBid'] as num?)?.toDouble(),
            openSelling: (entry['openAsk'] as num?)?.toDouble(),
            close: (entry['close'] as num?)?.toDouble(),
          );
        }
      }
    } on TruncgilApiException {
      rethrow;
    } on DioException catch (e) {
      throw TruncgilApiException(
        'altinapi bağlantı hatası: ${e.message}',
        cause: e,
      );
    }

    return TruncgilResponse(
      meta: TruncgilMeta(
        // Sunucu zamanı yoksa/parse edilemezse istemci zamanına düş.
        updateDate: sourceUpdatedAt ?? DateTime.now(),
        minAppVersion: minAppVersion,
        sourceStale: sourceStale,
      ),
      rates: rates,
    );
  }
}
