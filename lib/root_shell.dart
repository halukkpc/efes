import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'core/constants/app_strings.dart';
import 'core/theme/app_theme.dart';
import 'features/converter/presentation/pages/converter_page.dart';
import 'features/portfolio/presentation/pages/portfolio_page.dart';
import 'features/prices/presentation/pages/prices_page.dart';
import 'shared/widgets/app_bottom_nav.dart';

/// Uygulama kabuğu — en üstte marka şeridi, altında alt navigasyon ve sekmeler.
/// Sayfalar IndexedStack ile saklanır (sekme değişiminde state korunur).
class RootShell extends StatefulWidget {
  const RootShell({super.key});

  @override
  State<RootShell> createState() => _RootShellState();
}

class _RootShellState extends State<RootShell> {
  int _currentIndex = 0;

  static const _pages = <Widget>[
    PricesPage(),
    PortfolioPage(),
    ConverterPage(),
  ];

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
              child: IndexedStack(index: _currentIndex, children: _pages),
            ),
          ),
        ],
      ),
      bottomNavigationBar: AppBottomNav(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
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
    final bg = Theme.of(context).scaffoldBackgroundColor;

    return Material(
      color: bg,
      child: SafeArea(
        bottom: false,
        child: Container(
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.s2),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: colors.divider, width: 1)),
          ),
          child: Text(
            AppStrings.brandName,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.5,
              color: colors.accent,
            ),
          ),
        ),
      ),
    );
  }
}
