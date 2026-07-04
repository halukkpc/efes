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
  static const tabPortfolio = 'Portföy';
  static const tabConverter = 'Çevirici';
  static const tabAbout = 'Hakkında';

  // Hakkında sayfası — Efes Kuyumculuk tanıtımı
  static const aboutTitle = 'Hakkında';
  static const aboutHeading = 'Hakkımızda';
  static const aboutBody =
      'Efes Kuyumculuk, Adana Kuruköprü\'de altın ve döviz alım-satımıyla '
      'hizmet veren köklü bir kuyumcudur. Güler yüzlü ve güvenilir hizmet '
      'anlayışıyla, güncel altın ve döviz fiyatlarını takip etmeniz için '
      'buradayız. Aşağıdan bize kolayca ulaşabilir, konumumuza ve çalışma '
      'saatlerimize göz atabilirsiniz.';

  // Fiyatlar sayfası
  static const pricesAppBarTitle =
      'Fiyatlar'; // tabPrices ile aynı değer, farklı bağlam
  static const sectionGold = 'ALTIN';
  static const sectionMetal = 'GÜMÜŞ';
  static const sectionCurrency = 'DÖVİZ';
  static const buyLabel = 'Alış';
  static const sellLabel = 'Satış';

  // Fiyatlar — durum metinleri (BLoC state'leri)
  static const liveStatusUpdating = 'Güncelleniyor…';
  static const pricesErrorTitle = 'Fiyatlar yüklenemedi';
  static const pricesErrorRetry = 'Yeniden Dene';

  // Canlı durum göstergesi (LiveStatusIndicator)
  // Not: lastUpdatePrefix ile eşdeğer, ayrı tutuldu.
  static const liveStatusPrefix = 'Son güncelleme';
  static const lastUpdatePrefix = 'Son güncelleme';

  // Güncel-değil banner (StaleBanner)
  static const staleBannerTitle = 'Fiyatlar güncel değil';
  static const staleBannerLastPrefix = 'Son';
  static const staleBannerConnecting = 'bağlantı kontrol ediliyor';
  static const staleBannerRefresh = 'Yenile';

  // Portföy sayfası
  static const portfolioAppBarTitle =
      'Portföy'; // tabPortfolio ile aynı değer, farklı bağlam
  static const portfolioTotalValue = 'Toplam Portföy Değeri';
  static const portfolioTotalCost = 'Toplam maliyet';
  // Günlük değişim değil; API önceki gün kapanışı vermediğinden gösterilen değer
  // toplam kâr/zarar (dürüst etiket).
  static const portfolioProfitLoss = 'Kâr/Zarar';
  static const portfolioErrorTitle = 'Portföy yüklenemedi';
  static const portfolioMyAssets = 'VARLIKLARIM';
  static const portfolioAverageCostPrefix = 'ort.';
  static const emptyPortfolioTitle = 'Portföyün boş';
  static const emptyPortfolioDescription =
      'İlk varlığını ekle, kâr/zararını anlık takip etmeye başla.';
  static const emptyPortfolioCtaButton = 'İlk Varlığını Ekle';

  // Portföy — CRUD (BottomSheet ekle/düzenle, sil/geri-al)
  static const addPortfolioItemTitle = 'Varlık Ekle';
  static const editPortfolioItemTitle = 'Varlığı Düzenle';
  static const fieldAssetLabel = 'Varlık';
  static const fieldAmountLabel = 'Miktar';
  static const fieldAvgCostLabel = 'Ortalama Maliyet (₺)';
  static const actionSave = 'Kaydet';
  static const actionCancel = 'İptal';
  static const validationSelectAsset = 'Varlık seçin';
  static const validationInvalidAmount = 'Geçerli bir miktar girin';
  static const validationInvalidCost = 'Geçerli bir maliyet girin';
  static const portfolioItemDeleted = 'Kalem silindi';
  static const undo = 'Geri Al';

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
      'Efes hiçbir kişisel veri toplamaz. Portföyün yalnızca bu cihazda, '
      'yerel veritabanında saklanır; hiçbir sunucuya gönderilmez.\n\n'
      'Fiyat verileri Truncgil (finance.truncgil.com) genel API\'sinden '
      'alınır. Uygulama hesap/giriş gerektirmez, reklam veya takip içermez.\n\n'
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

  // Çevirici sayfası
  static const converterAppBarTitle = 'Çevirici';
  // Çeviride seçilebilir TRY (sentetik varlık — DB'de yok, pivot=1.0).
  static const converterTryName = 'Türk Lirası';
  static const converterTryShort = 'TRY';
  // Çevirici — etkileşimli (Parça 8)
  static const converterAmountFieldLabel = 'Miktar';
  static const converterResultFieldLabel = 'Karşılığı';
  static const converterSelectAssetTitle = 'Varlık Seç';
  static const converterEmptyResult = '—';
}
