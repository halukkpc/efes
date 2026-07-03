import 'package:flutter/material.dart';

/// Uygulama geneli sayfa geçişleri — sade, markalı, paketsiz.
///
/// Platform varsayılanı yerine yumuşak fade (+ küçük yukarı kayma) kullanılır;
/// abartısız ama "cilalı" bir his verir.

/// Alt sayfa push'ları (Ayarlar, İletişim, Rehber, Gizlilik…) için:
/// hafif fade + çok küçük yukarı kayma.
Route<T> appPageRoute<T>(Widget page) => PageRouteBuilder<T>(
  transitionDuration: const Duration(milliseconds: 260),
  reverseTransitionDuration: const Duration(milliseconds: 220),
  pageBuilder: (_, _, _) => page,
  transitionsBuilder: (_, animation, _, child) {
    final curved = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
    return FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.03),
          end: Offset.zero,
        ).animate(curved),
        child: child,
      ),
    );
  },
);

/// Saf fade — splash → ana ekran gibi kayma istemeyen geçişler için.
Route<T> fadeRoute<T>(Widget page) => PageRouteBuilder<T>(
  transitionDuration: const Duration(milliseconds: 420),
  pageBuilder: (_, _, _) => page,
  transitionsBuilder: (_, animation, _, child) =>
      FadeTransition(opacity: animation, child: child),
);
