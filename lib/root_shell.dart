import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';

import 'core/constants/app_strings.dart';
import 'core/constants/shop_info.dart';
import 'core/theme/app_theme.dart';
import 'features/about/presentation/pages/about_page.dart';
import 'features/map/presentation/pages/map_page.dart';
import 'features/prices/presentation/pages/prices_page.dart';
import 'shared/widgets/app_bottom_nav.dart';
import 'shared/widgets/app_disclaimer_footer.dart';

/// Uygulama kabuğu — en üstte marka şeridi, altında alt navigasyon ve sekmeler.
/// Sayfalar IndexedStack ile saklanır (sekme değişiminde state korunur).
///
/// Alt navigasyonun 4 sekmesinden 3'ü gerçek uygulama içi sayfa (Fiyatlar,
/// Harita, İletişim); Instagram sekmesi harici uygulama/tarayıcı açar,
/// IndexedStack'te karşılığı yoktur (bkz. _onTap, _pageIndex).
class RootShell extends StatefulWidget {
  const RootShell({super.key});

  @override
  State<RootShell> createState() => _RootShellState();
}

class _RootShellState extends State<RootShell>
    with SingleTickerProviderStateMixin {
  int _currentIndex = 0;

  // Sekme değişiminde yeni içeriği kısa bir fade ile getirir. IndexedStack
  // aynen korunduğu için sekme state'i (scroll, giriş) kaybolmaz — sadece
  // görsel bir yumuşama eklenir.
  late final AnimationController _fade = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 200),
    value: 1, // ilk kare tam opak
  );
  late final Animation<double> _fadeAnim = CurvedAnimation(
    parent: _fade,
    curve: Curves.easeOut,
  );

  static const _pages = <Widget>[PricesPage(), MapPage(), AboutPage()];

  /// Alt navigasyonun görsel sekme indeksi (0-3) → IndexedStack indeksi.
  /// Instagram (1) sayfa değildir; diğerleri: 0→Fiyatlar, 2→Harita, 3→İletişim.
  int get _pageIndex => switch (_currentIndex) {
        2 => 1, // MapPage
        3 => 2, // AboutPage (İletişim)
        _ => 0, // PricesPage
      };

  Future<void> _onTap(int index) async {
    if (index == 1) {
      // Instagram — harici uygulama/tarayıcı, sayfa değişmez.
      await _launch(ShopInfo.instagramUri);
      return;
    }
    if (index == _currentIndex) return;
    setState(() => _currentIndex = index);
    _fade.forward(from: 0);
  }

  Future<void> _launch(Uri uri) async {
    try {
      final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!ok && mounted) _showLaunchError();
    } catch (_) {
      if (mounted) _showLaunchError();
    }
  }

  void _showLaunchError() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text(AppStrings.contactLaunchError)),
    );
  }

  @override
  void dispose() {
    _fade.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          const _BrandBar(),
          // Marka şeridi üst çentiği tükettiği için sayfalar tekrar üst boşluk
          // eklemesin (çift padding olmasın).
          Expanded(
            child: MediaQuery.removePadding(
              context: context,
              removeTop: true,
              child: FadeTransition(
                opacity: _fadeAnim,
                child: IndexedStack(index: _pageIndex, children: _pages),
              ),
            ),
          ),
          // Mağaza bilgilendirme şeridi — alt navigasyonun hemen üstünde.
          const AppDisclaimerFooter(),
        ],
      ),
      bottomNavigationBar: AppBottomNav(
        currentIndex: _currentIndex,
        onTap: _onTap,
      ),
    );
  }
}

/// En üstteki kalıcı marka şeridi — her sekmede görünür.
class _BrandBar extends StatelessWidget {
  const _BrandBar();

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    // Marka şeridi sayfa gövdesinden görsel olarak ayrılsın diye hafif farklı
    // bir panel tonu (controlSurface) kullanır — düz scaffold arka planı değil.
    final bg = colors.controlSurface;

    return Material(
      color: bg,
      child: SafeArea(
        bottom: false,
        child: Container(
          // Şerit tüm genişliği kaplar — yoksa Container içeriğe göre daralır,
          // panel ortada kutu gibi kalır.
          width: double.infinity,
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.s2),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: colors.divider, width: 1)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Marka logosu (lotus) — dosya yoksa boş geç (çökme yok).
              Image.asset(
                'assets/images/efes_logo.png',
                height: 37,
                fit: BoxFit.contain,
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              ),
              const SizedBox(height: 4),
              Text(
                AppStrings.brandName,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.6,
                  color: colors.accent,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
