/// Efes'in Cloudflare Worker'ı (efes-price-proxy) — fiyat proxy'si VE statik
/// sayfalar (gizlilik vb.) için tek kaynak taban URL. İki farklı yerde aynı
/// domain'in yazılıp sapması riskini önlemek için burada merkezi tutulur.
class ApiConfig {
  ApiConfig._();

  static const workerBaseUrl = 'https://efes-price-proxy.haluk-kpc.workers.dev';
}
