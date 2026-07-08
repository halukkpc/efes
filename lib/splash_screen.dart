import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'core/constants/app_strings.dart';
import 'core/navigation/app_transitions.dart';
import 'core/theme/app_theme.dart';
import 'core/update/update_gate.dart';
import 'root_shell.dart';

/// Açılış ekranı — marka ("EFES KUYUMCULUK") kısa süre gösterilip ana kabuğa
/// geçilir. Uygulama içi splash (native değil).
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  Timer? _timer;

  // Giriş animasyonu — logo + yazı yumuşak fade + hafif büyüyerek belirir.
  late final AnimationController _intro = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
  );
  late final Animation<double> _fade = CurvedAnimation(
    parent: _intro,
    curve: Curves.easeOut,
  );
  late final Animation<double> _scale = Tween<double>(
    begin: 0.86,
    end: 1,
  ).animate(CurvedAnimation(parent: _intro, curve: Curves.easeOutBack));

  @override
  void initState() {
    super.initState();
    _intro.forward();
    _timer = Timer(const Duration(milliseconds: 1800), () {
      if (!mounted) return;
      // RootShell'i zorunlu-güncelleme kapısıyla sarmala: ana kabuk mount
      // olunca bir kez sürüm kontrolü yapılır (fail-open).
      Navigator.of(
        context,
      ).pushReplacement(fadeRoute(const UpdateGate(child: RootShell())));
    });
  }

  @override
  void dispose() {
    _intro.dispose();
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Scaffold(
      body: Center(
        child: FadeTransition(
          opacity: _fade,
          child: ScaleTransition(
            scale: _scale,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Marka logosu (lotus). Dosya yoksa çökme — altın işarete düş.
                Image.asset(
                  'assets/images/efes_logo.png',
                  width: 180,
                  fit: BoxFit.contain,
                  errorBuilder: (_, _, _) => _fallbackMark(colors),
                ),
                const SizedBox(height: AppSpacing.s6),
                Text(
                  AppStrings.brandName,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 2,
                    color: colors.accent,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Logo asset'i bulunamazsa gösterilen yedek altın işaret (eski splash marka).
  Widget _fallbackMark(AppColors colors) => Container(
    width: 64,
    height: 64,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      gradient: RadialGradient(
        colors: [
          colors.accent.withValues(alpha: 0.22),
          colors.accent.withValues(alpha: 0),
        ],
      ),
    ),
    child: Center(
      child: Container(
        width: 20,
        height: 20,
        decoration: BoxDecoration(color: colors.accent, shape: BoxShape.circle),
      ),
    ),
  );
}
