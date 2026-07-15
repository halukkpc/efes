import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/app_theme.dart';

/// Liste bölüm başlığı — şu an tek kart var ("BİRİM").
///
/// [trailing] verilirse başlığın sağına yerleştirilir (ör. Alış/Satış sütun
/// etiketleri); bu durumda sağ iç boşluk satır padding'ine (s3) düşürülür ki
/// sağdaki içerik alttaki fiyat sütunlarıyla hizalansın.
class PriceSectionHeader extends StatelessWidget {
  final String title;
  final Widget? trailing;

  const PriceSectionHeader(this.title, {super.key, this.trailing});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        top: AppSpacing.s4,
        bottom: AppSpacing.s2,
        left: AppSpacing.s4,
        right: trailing == null ? AppSpacing.s4 : AppSpacing.s3,
      ),
      child: Row(
        children: [
          Text(
            title,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.32, // 0.12em × 11px
              color: context.appColors.textSecondary,
            ),
          ),
          if (trailing != null) ...[const Spacer(), trailing!],
        ],
      ),
    );
  }
}
