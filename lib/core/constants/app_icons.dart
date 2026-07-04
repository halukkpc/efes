import 'package:flutter/widgets.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// Uygulama genelindeki ikonların tek merkezi.
///
/// Tasarım Phosphor ikon setine göre çizildi; phosphor_flutter Flutter 3.44
/// ile derlenemediği için Lucide ile değiştirildi (`lucide_icons_flutter`).
/// Görsel stil çok yakın (aynı ikon ailesi felsefesi, ince çizgi).
/// Yorumlardaki `phosphor:` etiketi orijinal tasarım ikonunu belgeler.
/// Set değişirse yalnızca bu dosya güncellenir.
class AppIcons {
  AppIcons._();

  // Alt navigasyon
  static const IconData navPrices = LucideIcons.list; // phosphor: list
  static const IconData navPortfolio =
      LucideIcons.pieChart; // phosphor: chartPieSlice
  static const IconData navConverter =
      LucideIcons.arrowRightLeft; // phosphor: arrowsLeftRight

  // Prices AppBar — tema geçişi (koyu temada güneş, açık temada ay göster).
  static const IconData lightMode = LucideIcons.sun;
  static const IconData darkMode = LucideIcons.moon;

  // Alt navigasyon — Hakkında sekmesi
  static const IconData info = LucideIcons.info; // phosphor: info

  // StaleBanner
  static const IconData staleWarning =
      LucideIcons.alertTriangle; // phosphor: warning

  // ConverterPage swap butonu
  static const IconData swapDown = LucideIcons.arrowDown; // phosphor: arrowDown

  // EmptyPortfolioView
  static const IconData vault = LucideIcons.wallet; // phosphor: vault

  // Portföy — kalem ekleme (FAB)
  static const IconData add = LucideIcons.plus; // phosphor: plus

  // Favori işareti
  static const IconData star = LucideIcons.star; // phosphor: star

  // İletişim sayfası
  static const IconData store = LucideIcons.store; // mağaza (Ayarlar tile)
  static const IconData phone = LucideIcons.phone; // telefon
  static const IconData mapPin = LucideIcons.mapPin; // adres/konum
  static const IconData clock = LucideIcons.clock; // çalışma saatleri
  static const IconData directions =
      LucideIcons.navigation; // yol tarifi (Haritada Aç)
  static const IconData chevronRight = LucideIcons.chevronRight; // tile oku
  // Marka logoları — Font Awesome brands (Lucide marka ikonu vermiyor).
  // FA 11'de ikonlar FaIconData; `.data` ile standart IconData'ya çevrilir
  // (WhatsApp/Instagram kare olduğundan Icon() ile hizalama sorunu olmaz).
  // `.data` const-değil olduğundan bunlar `final` (const değil).
  static final IconData whatsapp = FontAwesomeIcons.whatsapp.data;
  static final IconData instagram = FontAwesomeIcons.instagram.data;
}
