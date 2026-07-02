import 'package:flutter/widgets.dart';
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

  // Prices AppBar
  static const IconData search =
      LucideIcons.search; // phosphor: magnifyingGlass
  static const IconData settings = LucideIcons.settings; // phosphor: gearSix
  static const IconData close = LucideIcons.x; // phosphor: x (arama kapat)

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
}
