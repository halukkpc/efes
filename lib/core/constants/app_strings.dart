/// Uygulamadaki tüm kullanıcıya görünen Türkçe metinler burada toplanır.
/// Hardcoded string yok — her metin buradan referanslanır.
class AppStrings {
  AppStrings._();

  static const appTitle = 'Efes';
  static const brandName = 'EFES KUYUMCULUK';

  /// Her ekranın altında görünen mağaza bilgilendirme notu.
  static const storeDisclaimer =
      'Fiyatlarımız bilgilendirme amaçlıdır. En güncel fiyatlar için, siz '
      'değerli müşterilerimizi mağazamıza bekleriz.';

  // Alt navigasyon sekme etiketleri — 4 sekme.
  static const tabPrices = 'Fiyatlar';
  static const tabInstagram = 'Instagram';
  static const tabHarita = 'Harita';
  static const tabContact = 'İletişim';

  // Harita sayfası (uygulama içi tam ekran).
  static const mapTitle = 'Harita';

  // Hakkında sayfası — Efes Kuyumculuk tanıtımı
  static const aboutTitle = 'Hakkında';
  static const aboutHeading = 'Hakkımızda';
  static const aboutBody =
      'Efes Kuyumculuk, Adana Kuruköprü\'de altın alım-satımıyla hizmet '
      'veren köklü bir kuyumcudur. Güler yüzlü ve güvenilir hizmet '
      'anlayışıyla, güncel altın fiyatlarını takip etmeniz için buradayız. '
      'Aşağıdan bize kolayca ulaşabilir, konumumuza ve çalışma saatlerimize '
      'göz atabilirsiniz.';

  // Fiyatlar sayfası
  /// "Son güncelleme" satırının hemen altında gösterilen kısa uyarı notu.
  static const pricesInfoNote = 'Fiyatlarımız bilgilendirme amaçlıdır.';
  static const pricesAppBarTitle =
      'Fiyatlar'; // tabPrices ile aynı değer, farklı bağlam
  /// Tek fiyat kartının başlığı. (Bir de "DÖVİZ" kartı vardı; döviz kalemleri
  /// v16'da kaldırılınca kart hep boş kaldı ve silindi.)
  static const sectionUnit = 'BİRİM';
  static const buyLabel = 'Alış';
  static const sellLabel = 'Satış';

  // Zorunlu güncelleme kapısı (UpdateGate)
  static const updateRequiredTitle = 'Güncelleme Gerekli';
  static const updateRequiredBody =
      'Bu sürüm artık desteklenmiyor. Devam etmek için lütfen uygulamayı '
      'güncelleyin.';
  static const updateRequiredButton = 'Güncelle';
  static const updateLaunchError = 'Mağaza açılamadı';

  // Yumuşak güncelleme (Play In-App Update) — zorunlu kapıdan AYRI. İndirme
  // arka planda biter, kullanıcı akışı hiç kesilmez; kurulum için yeniden
  // başlatma gerektiği bu şeritle bildirilir ve kullanıcı erteleyebilir.
  static const updateReadyBody = 'Yeni sürüm indirildi';
  static const updateReadyButton = 'Yeniden Başlat';

  // Açılış hatası (StartupFailureApp) — DI/DB/ayar yüklemesi patladığında.
  // runApp hiç çağrılamadığı için kullanıcı aksi halde siyah ekranda kalırdı.
  static const startupErrorTitle = 'Uygulama başlatılamadı';
  static const startupErrorBody =
      'Beklenmeyen bir sorun oluştu. Lütfen uygulamayı tamamen kapatıp '
      'yeniden açın.';

  // Fiyatlar — durum metinleri (BLoC state'leri)
  static const pricesErrorTitle = 'Fiyatlar yüklenemedi';
  static const pricesErrorRetry = 'Yeniden Dene';

  /// Bağlantı VAR ama fiyat kaynağı erişilemez + hiç veri yokken gösterilen
  /// gövde metni (kullanıcı kendi internetini suçlamasın).
  static const pricesErrorSourceBody =
      'Fiyat sunucusuna şu an ulaşılamıyor. Lütfen daha sonra tekrar deneyin.';

  // Bağlantı yok ekranı (NoConnectionView) — tüm tab'larda ortak.
  static const noConnectionTitle = 'Bağlantı Yok';
  static const noConnectionMessage =
      'Lütfen internet bağlantınızı kontrol edin.';
  static const noConnectionRetry = 'Tekrar Dene';

  // Bağlantı/kaynak şeritleri (ConnectionBanner) — veri varken; fiyatlar
  // görünür kalır ama "canlı değil" uyarısı belirgin gösterilir.
  static const offlineBannerTitle = 'İnternet bağlantısı yok';
  static const offlineBannerSubtitle = 'Gösterilen fiyatlar güncel olmayabilir';
  // Offline şeridinde son fiyat zamanı — "Son fiyat: 9 Tem 14:32".
  static const offlineBannerLastPrefix = 'Son fiyat';
  static const sourceBannerTitle = 'Fiyat sunucusuna ulaşılamıyor';
  static const sourceBannerSubtitle =
      'Bağlantınız var; birazdan tekrar denenecek';

  // Kaynak-erişilemez şeridindeki (ConnectionBanner) yenile düğmesi.
  static const staleBannerRefresh = 'Yenile';

  // Ayarlar sayfası kaldırıldı (yenileme sıklığı 2 sn'ye sabitlendi, tema
  // düğmesi Fiyatlar sayfasında) — kalan iki string AboutPage'in bağlantıları.
  static const settingsPrivacy = 'Gizlilik';
  static const settingsLicenses = 'Açık kaynak lisansları';

  // Gizlilik sayfası
  static const privacyTitle = 'Gizlilik';

  /// DİKKAT: Bu metin Play Console'daki Data Safety beyanı ve worker'daki
  /// /privacy sayfasıyla TUTARLI kalmalı. Üçü birbiriyle çelişirse Play'in
  /// Kullanıcı Verileri politikası ihlal edilmiş olur.
  static const privacyBody =
      'Efes Kuyumculuk hesap veya giriş gerektirmez; reklam ve reklam takibi '
      'içermez. Adınız, telefon numaranız veya konumunuz gibi kişisel '
      'bilgileriniz toplanmaz.\n\n'
      'Uygulama beklenmeyen bir hata verdiğinde, sorunu giderebilmemiz için '
      'teşhis bilgisi toplanır: hatanın teknik ayrıntısı, cihaz modeli, '
      'işletim sistemi sürümü ve uygulama sürümü. Bu kayıtlar Google Firebase '
      'Crashlytics ile işlenir, yalnızca hataları gidermek için kullanılır ve '
      'üçüncü taraflarla paylaşılmaz.\n\n'
      'Fiyat verileri altinapi.com genel API\'sinden alınır. Uygulama ile '
      'ilgili tüm ayarlar cihazınızda yerel olarak tutulur.\n\n'
      'Bu uygulama, Efes Kuyumculuk müşterileri için Logiko Studio tarafından '
      'geliştirilmiştir.';

  // İletişim sayfası (mağaza bilgileri)
  static const settingsContact = 'İletişim';
  static const contactTitle = 'İletişim';
  static const contactPhoneLabel = 'Telefon';
  static const contactHoursLabel = 'Çalışma Saatleri';
  static const contactOpenNow = 'Şu anda açık';
  static const contactClosedNow = 'Şu anda kapalı';
  static const contactDirections = 'Haritada Aç';
  static const contactWhatsappLabel = 'WhatsApp';
  static const contactInstagramLabel = 'Instagram';
  static const contactSectionStore = 'MAĞAZA';
  static const shopClosed = 'Kapalı';
  static const contactLaunchError = 'Açılamadı';
}
