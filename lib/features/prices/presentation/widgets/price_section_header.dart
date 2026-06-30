import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/app_theme.dart';

/// "ALTIN" / "DÖVİZ" gibi liste bölüm başlıkları.
class PriceSectionHeader extends StatelessWidget {
  final String title;

  const PriceSectionHeader(this.title, {super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(
        top: AppSpacing.s4,
        bottom: AppSpacing.s2,
        left: AppSpacing.s4,
        right: AppSpacing.s4,
      ),
      child: Text(
        title,
        style: GoogleFonts.plusJakartaSans(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          letterSpacing: 1.32, // 0.12em × 11px
          color: context.appColors.textSecondary,
        ),
      ),
    );
  }
}
