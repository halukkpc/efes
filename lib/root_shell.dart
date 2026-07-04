import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'core/constants/app_strings.dart';
import 'core/theme/app_theme.dart';
import 'features/about/presentation/pages/about_page.dart';
import 'features/converter/presentation/pages/converter_page.dart';
import 'features/portfolio/presentation/pages/portfolio_page.dart';
import 'features/prices/presentation/pages/prices_page.dart';
import 'shared/widgets/app_bottom_nav.dart';
import 'shared/widgets/app_disclaimer_footer.dart';

/// Uygulama kabuğu — en üstte marka şeridi, altında alt navigasyon ve sekmeler.
/// Sayfalar IndexedStack ile saklanır (sekme değişiminde state korunur).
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

  static const _pages = <Widget>[
    PricesPage(),
    PortfolioPage(),
    ConverterPage(),
    AboutPage(),
  ];

  void _onTap(int index) {
    if (index == _currentIndex) return;
    setState(() => _currentIndex = index);
    _fade.forward(from: 0);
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
                child: IndexedStack(index: _currentIndex, children: _pages),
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
