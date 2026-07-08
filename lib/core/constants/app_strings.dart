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

  // Alt navigasyon sekmeleri
  static const tabPrices = 'Fiyatlar';
  static const tabInstagram = 'Instagram';
  static const tabHarita = 'Harita';
  static const tabAbout = 'Hakkında';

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
  /// Altın + gümüş birleşik kart başlığı (ayrı kart yok — bkz. prices_page.dart).
  static const sectionUnit = 'BİRİM';
  static const sectionCurrency = 'DÖVİZ';
  static const buyLabel = 'Alış';
  static const sellLabel = 'Satış';

  // Zorunlu güncelleme kapısı (UpdateGate)
  static const updateRequiredTitle = 'Güncelleme Gerekli';
  static const updateRequiredBody =
      'Bu sürüm artık desteklenmiyor. Devam etmek için lütfen uygulamayı '
      'güncelleyin.';
  static const updateRequiredButton = 'Güncelle';
  static const updateLaunchError = 'Mağaza açılamadı';

  // Fiyatlar — durum metinleri (BLoC state'leri)
  static const liveStatusUpdating = 'Güncelleniyor…';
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
  static const sourceBannerTitle = 'Fiyat sunucusuna ulaşılamıyor';
  static const sourceBannerSubtitle =
      'Bağlantınız var; birazdan tekrar denenecek';

  // Canlı durum göstergesi (LiveStatusIndicator)
  // Not: lastUpdatePrefix ile eşdeğer, ayrı tutuldu.
  static const liveStatusPrefix = 'Son güncelleme';
  static const lastUpdatePrefix = 'Son güncelleme';

  // Güncel-değil banner (StaleBanner)
  static const staleBannerTitle = 'Fiyatlar güncel değil';
  static const staleBannerLastPrefix = 'Son';
  static const staleBannerConnecting = 'bağlantı kontrol ediliyor';
  static const staleBannerRefresh = 'Yenile';

  // Ayarlar sayfası — bölüm başlıkları zaten büyük harf (Türkçe İ/I için
  // toUpperCase kullanılmıyor).
  static const settingsTitle = 'Ayarlar';
  static const settingsAppearance = 'GÖRÜNÜM';
  static const themeDark = 'Koyu';
  static const themeLight = 'Açık';
  static const themeSystem = 'Sistem';
  static const settingsData = 'VERİ YENİLEME SIKLIĞI';
  static const refresh15 = '15 saniye';
  static const refresh30 = '30 saniye';
  static const refresh60 = '1 dakika';
  static const settingsAbout = 'HAKKINDA';
  static const settingsVersion = 'Sürüm';
  static const settingsDataSource = 'Veri kaynağı';
  static const settingsPrivacy = 'Gizlilik';
  static const settingsLicenses = 'Açık kaynak lisansları';
  static const settingsDisclaimer =
      'Bu uygulama yatırım tavsiyesi vermez; fiyatlar yalnızca bilgilendirme amaçlıdır.';

  // Gizlilik sayfası
  static const privacyTitle = 'Gizlilik';
  static const privacyBody =
      'Efes hiçbir kişisel veri toplamaz. Fiyat verileri altinapi.com genel '
      'API\'sinden alınır. Uygulama hesap/giriş gerektirmez, reklam veya '
      'takip içermez.\n\n'
      'Ayarların (tema, yenileme sıklığı) cihazında yerel olarak tutulur.';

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
