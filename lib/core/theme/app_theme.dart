// lib/core/theme/app_theme.dart
//
// Efes — Tasarım sisteminden (Efes_Tasarim_Sistemi.html) birebir token aktarımı.
// Plus Jakarta Sans (UI) + JetBrains Mono (rakamlar) için pubspec.yaml'a google_fonts ekle.

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Renk tokenları — dark birincil, light eksiksiz.
/// ColorScheme'in karşılayamadığı semantik renkler için AppColors extension'ı.
class AppColors extends ThemeExtension<AppColors> {
  final Color up; // artış (yeşil)
  final Color down; // düşüş (kırmızı)
  final Color neutral; // değişmedi
  final Color stale; // güncel-değil uyarısı (turuncu)
  final Color accent; // marka altını
  final Color textSecondary;
  final Color divider;

  /// Hafif yükseltilmiş kontrol yüzeyi (AppBar ikon butonu, çevirici varlık
  /// çipi). Zeminden ayrışan nötr dolgu — her iki temada da uyumlu.
  final Color controlSurface;

  const AppColors({
    required this.up,
    required this.down,
    required this.neutral,
    required this.stale,
    required this.accent,
    required this.textSecondary,
    required this.divider,
    required this.controlSurface,
  });

  // Koyu tema değerleri
  static const dark = AppColors(
    up: Color(0xFF33C083),
    down: Color(0xFFF2585F),
    neutral: Color(0xFF6B7280),
    stale: Color(0xFFF2884B),
    accent: Color(0xFFE8B04B),
    textSecondary: Color(0xFF8B92A1),
    divider: Color(0xFF262A33),
    controlSurface: Color(0xFF1E222A),
  );

  // Açık tema değerleri (kontrast için ton kayması)
  static const light = AppColors(
    up: Color(0xFF12A05B),
    down: Color(0xFFD63A3F),
    neutral: Color(0xFF8A91A0),
    stale: Color(0xFFC2731C),
    accent: Color(0xFFB8862B), // metinde #8A6212 kullan
    textSecondary: Color(0xFF5B6472),
    divider: Color(0xFFE4E7EC),
    controlSurface: Color(0xFFEAECEF),
  );

  @override
  AppColors copyWith({
    Color? up,
    Color? down,
    Color? neutral,
    Color? stale,
    Color? accent,
    Color? textSecondary,
    Color? divider,
    Color? controlSurface,
  }) => AppColors(
    up: up ?? this.up,
    down: down ?? this.down,
    neutral: neutral ?? this.neutral,
    stale: stale ?? this.stale,
    accent: accent ?? this.accent,
    textSecondary: textSecondary ?? this.textSecondary,
    divider: divider ?? this.divider,
    controlSurface: controlSurface ?? this.controlSurface,
  );

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    return AppColors(
      up: Color.lerp(up, other.up, t)!,
      down: Color.lerp(down, other.down, t)!,
      neutral: Color.lerp(neutral, other.neutral, t)!,
      stale: Color.lerp(stale, other.stale, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      divider: Color.lerp(divider, other.divider, t)!,
      controlSurface: Color.lerp(controlSurface, other.controlSurface, t)!,
    );
  }
}

/// Spacing tokens — 8pt grid
class AppSpacing {
  static const double s1 = 4;
  static const double s2 = 8;
  static const double s3 = 12;
  static const double s4 = 16; // ekran kenar padding
  static const double s6 = 24;
  static const double s8 = 32;
  static const double s12 = 48;
}

/// Köşe yarıçapı tokenları
class AppRadius {
  static const double sm = 8; // çip
  static const double md = 10; // buton
  static const double lg = 12; // input
  static const double xl = 16; // kart
  static const double xxl = 20; // bottom sheet üst
  static const double full = 999;
}

/// Tipografi — UI: Plus Jakarta Sans, rakamlar: JetBrains Mono (tabular)
class AppTypography {
  static TextStyle screenTitle(Color c) => GoogleFonts.plusJakartaSans(
    fontSize: 20,
    fontWeight: FontWeight.w700,
    height: 1.2,
    letterSpacing: -0.2,
    color: c,
  );

  static TextStyle sectionTitle(Color c) => GoogleFonts.plusJakartaSans(
    fontSize: 16,
    fontWeight: FontWeight.w700,
    height: 1.3,
    color: c,
  );

  static TextStyle balanceHero(Color c) => GoogleFonts.jetBrainsMono(
    fontSize: 40,
    fontWeight: FontWeight.w700,
    height: 1.05,
    letterSpacing: -0.4,
    color: c,
    fontFeatures: const [FontFeature.tabularFigures()],
  );

  // Çevirici kartındaki orta boy rakam — balanceHero'nun küçük kardeşi.
  static TextStyle balanceMedium(Color c) => GoogleFonts.jetBrainsMono(
    fontSize: 24,
    fontWeight: FontWeight.w700,
    height: 1.1,
    letterSpacing: -0.2,
    color: c,
    fontFeatures: const [FontFeature.tabularFigures()],
  );

  static TextStyle rowPrice(Color c) => GoogleFonts.jetBrainsMono(
    fontSize: 17,
    fontWeight: FontWeight.w600,
    height: 1.3,
    color: c,
    fontFeatures: const [FontFeature.tabularFigures()],
  );

  static TextStyle body(Color c) => GoogleFonts.plusJakartaSans(
    fontSize: 15,
    fontWeight: FontWeight.w400,
    height: 1.5,
    color: c,
  );

  static TextStyle caption(Color c) => GoogleFonts.plusJakartaSans(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    height: 1.4,
    color: c,
  );

  static TextStyle button(Color c) => GoogleFonts.plusJakartaSans(
    fontSize: 15,
    fontWeight: FontWeight.w600,
    height: 1,
    color: c,
  );
}

/// Theme builder'ları — main.dart'ta MaterialApp.theme/darkTheme'e ver.
class AppTheme {
  static ThemeData dark() {
    const bg = Color(0xFF0E1014);
    const surface = Color(0xFF16191F);
    const textPrimary = Color(0xFFF2F4F7);
    const accent = Color(0xFFE8B04B);

    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: bg,
      colorScheme: const ColorScheme.dark(
        primary: accent,
        onPrimary: Color(0xFF1A1407),
        secondary: accent,
        surface: surface,
        onSurface: textPrimary,
        error: Color(0xFFF2585F),
      ),
      dividerColor: AppColors.dark.divider,
      extensions: const [AppColors.dark],
      // ... appBarTheme, cardTheme vb. ihtiyaca göre eklenir
    );
  }

  static ThemeData light() {
    const bg = Color(0xFFF4F5F7);
    const surface = Color(0xFFFFFFFF);
    const textPrimary = Color(0xFF14171C);
    const accent = Color(0xFFB8862B);

    return ThemeData(
      brightness: Brightness.light,
      scaffoldBackgroundColor: bg,
      colorScheme: const ColorScheme.light(
        primary: accent,
        onPrimary: Colors.white,
        secondary: accent,
        surface: surface,
        onSurface: textPrimary,
        error: Color(0xFFD63A3F),
      ),
      dividerColor: AppColors.light.divider,
      extensions: const [AppColors.light],
    );
  }
}

// Kullanım: context.appColors.up
extension AppColorsContext on BuildContext {
  AppColors get appColors => Theme.of(this).extension<AppColors>()!;
}
