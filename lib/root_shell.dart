import 'package:flutter/material.dart';

import 'features/converter/presentation/pages/converter_page.dart';
import 'features/portfolio/presentation/pages/portfolio_page.dart';
import 'features/prices/presentation/pages/prices_page.dart';
import 'shared/widgets/app_bottom_nav.dart';

/// Uygulama kabuğu — alt navigasyon ve sekme içerikleri.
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
      body: IndexedStack(index: _currentIndex, children: _pages),
      bottomNavigationBar: AppBottomNav(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
      ),
    );
  }
}
