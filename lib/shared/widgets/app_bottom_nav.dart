import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/constants/app_icons.dart';
import '../../core/constants/app_strings.dart';
import '../../core/theme/app_theme.dart';

/// Alt navigasyon — 4 sekme: Fiyatlar, Instagram, Harita, İletişim.
/// Instagram sekmesine basınca sayfa değiştirmez, harici uygulama açar
/// (bkz. RootShell._onTap). Harita sekmesi uygulama içi tam ekran haritayı
/// (MapPage) açar; harici Maps'i AÇMAZ — o yalnız "Haritada Aç" butonundan.
/// Üst kenarda 1px divider, ~78px yükseklik + alt safe area.
class AppBottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const AppBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  // Pasif sekme rengi. // TODO: token'a taşınacak
  static const _inactiveColor = Color(0xFF7C828E);

  static const double _barHeight = 78;
  static const double _iconSize = 26;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final bottomInset = MediaQuery.of(context).padding.bottom;

    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        border: Border(top: BorderSide(color: colors.divider, width: 1)),
      ),
      padding: EdgeInsets.only(bottom: bottomInset),
      child: SizedBox(
        height: _barHeight,
        child: Row(
          children: [
            _NavItem(
              icon: AppIcons.navPrices,
              label: AppStrings.tabPrices,
              active: currentIndex == 0,
              activeColor: colors.accent,
              inactiveColor: _inactiveColor,
              iconSize: _iconSize,
              onTap: () => onTap(0),
            ),
            _NavItem(
              icon: AppIcons.instagram,
              imagePath: 'assets/images/instagram_icon.png',
              label: AppStrings.tabInstagram,
              // Sayfa değil, harici bağlantı — hiçbir zaman "aktif" görünmez.
              active: false,
              activeColor: colors.accent,
              inactiveColor: _inactiveColor,
              iconSize: _iconSize,
              onTap: () => onTap(1),
            ),
            _NavItem(
              icon: AppIcons.mapPin,
              imagePath: 'assets/images/maps_icon.webp',
              label: AppStrings.tabHarita,
              active: currentIndex == 2,
              activeColor: colors.accent,
              inactiveColor: _inactiveColor,
              iconSize: _iconSize,
              onTap: () => onTap(2),
            ),
            _NavItem(
              icon: AppIcons.contact,
              label: AppStrings.tabContact,
              active: currentIndex == 3,
              activeColor: colors.accent,
              inactiveColor: _inactiveColor,
              iconSize: _iconSize,
              onTap: () => onTap(3),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String? imagePath;
  final String label;
  final bool active;
  final Color activeColor;
  final Color inactiveColor;
  final double iconSize;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    this.imagePath,
    required this.label,
    required this.active,
    required this.activeColor,
    required this.inactiveColor,
    required this.iconSize,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = active ? activeColor : inactiveColor;
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (imagePath != null)
              // Renkli marka logosu (Instagram/Maps) — `color` tint UYGULANMAZ,
              // yoksa logo tek renk bloğa döner. Orijinal renkleriyle gösterilir.
              // errorBuilder: dosya eksik/bozuksa kırmızı hata kutusu yerine
              // ikon setindeki karşılığına düşer.
              Image.asset(
                imagePath!,
                width: iconSize,
                height: iconSize,
                errorBuilder: (_, _, _) =>
                    Icon(icon, size: iconSize, color: color),
              )
            else
              Icon(icon, size: iconSize, color: color),
            const SizedBox(height: AppSpacing.s1),
            Text(
              label,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
