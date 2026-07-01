import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/constants/app_icons.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_theme.dart';

/// Portföy boş durum ekranı — ilk varlık ekleme davetiyesi.
class EmptyPortfolioView extends StatelessWidget {
  /// CTA butonuna basınca çağrılır (AddSheet açar). null ise buton pasif.
  final VoidCallback? onAddPressed;

  const EmptyPortfolioView({super.key, this.onAddPressed});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final scheme = Theme.of(context).colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // 88×88 radial halo dairesi + cüzdan ikonu
            Container(
              width: 88,
              height: 88,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    colors.accent.withValues(alpha: 0.18),
                    colors.accent.withValues(alpha: 0),
                  ],
                ),
              ),
              child: Center(
                child: Icon(AppIcons.vault, size: 48, color: colors.accent),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              AppStrings.emptyPortfolioTitle,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: scheme.onSurface,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              AppStrings.emptyPortfolioDescription,
              style: AppTypography.body(
                colors.textSecondary,
              ).copyWith(fontSize: 14),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: onAddPressed,
                style: ElevatedButton.styleFrom(
                  backgroundColor: colors.accent,
                  foregroundColor: scheme.onPrimary,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                  ),
                ),
                child: Text(
                  AppStrings.emptyPortfolioCtaButton,
                  style: AppTypography.button(scheme.onPrimary),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
