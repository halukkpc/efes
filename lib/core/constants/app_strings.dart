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
  static const tabBozdurma = 'Bozdurma';

  // Altın bozdurma hesap makinesi
  static const bozdurmaTitle = 'Altın Bozdurma';
  static const bozdurmaAyarLabel = 'Ayar';
  static const bozdurmaAmountLabel = 'Gram miktarı';
  static const bozdurmaAmountHint = 'örn. 12,5';
  static const bozdurmaResultLabel = 'Tahmini karşılığı';
  static const bozdurmaWaiting = 'Fiyat bekleniyor…';
  static const bozdurmaReferenceLabel = '24 ayar has alış';
  static const bozdurmaNote =
      'Tahmini piyasa karşılığıdır; kuyumcu işçilik ve fire düşebilir. '
      'Kesin değer için mağazaya danışın.';
  static const bozdurmaMilyemSuffix = 'milyem';

  // Ayar & Milyem rehberi
  static const rehberTitle = 'Ayar & Milyem Rehberi';
  static const rehberTableAyar = 'Ayar';
  static const rehberTableMilyem = 'Milyem';
  static const rehberTableNote = 'Açıklama';
  static const rehberIntro =
      'Altının saflığı "ayar" ve "milyem" ile ölçülür. Bu rehber, hangi ayarın '
      'ne kadar saf altın içerdiğini gösterir.';
  static const rehberAyarBody =
      'Ayar, altının saflığını 24 üzerinden anlatır. 24 ayar saf altındır; '
      '22 ayar, 24 birimin 22\'si altın, kalanı alaşım demektir. Ayar düştükçe '
      'altın oranı ve değer azalır.';
  static const rehberMilyemBody =
      'Milyem, saflığı binde olarak verir. 24 ayar ≈ 1000 milyem, 22 ayar = 916 '
      'milyem (binde 916 altın). Kuyumcular hesabı genelde milyem üzerinden yapar.';
  static const rehberHasBody =
      'Has altın, ulaşılabilen en saf altındır (24 ayar). Gram altın ve tüm '
      'ayarlı ürünlerin değeri has altın fiyatından türetilir.';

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
  static const portfolioToday =
      'Bugün'; // (kullanılmıyor — bkz. portfolioProfitLoss)
  // "Bugün" günlük değişimi ima ediyordu; API önceki gün kapanışı vermediğinden
  // gösterilen değer toplam kâr/zarar. Dürüst etiket:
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
  static const contactAddressLabel = 'Adres';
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
  static const converterFromLabel = 'Gram Altın';
  static const converterToLabel = 'Türk Lirası';
  static const converterUnitGram = 'gram';
  static const converterUnitTry = '₺ TRY';
  // Çeviride seçilebilir TRY (sentetik varlık — DB'de yok, pivot=1.0).
  static const converterTryName = 'Türk Lirası';
  static const converterTryShort = 'TRY';
  // Çevirici — etkileşimli (Parça 8)
  static const converterAmountFieldLabel = 'Miktar';
  static const converterResultFieldLabel = 'Karşılığı';
  static const converterSelectAssetTitle = 'Varlık Seç';
  static const converterEmptyResult = '—';
}
