import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/constants/gold_purity.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/app_disclaimer_footer.dart';

/// Ayar & Milyem rehberi — altın saflığını (ayar/milyem) açıklayan bilgi sayfası.
/// Yatırım tavsiyesi yok; yalnızca "hangi ayar ne kadar saf" bilgisi.
class RehberPage extends StatelessWidget {
  const RehberPage({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final colors = context.appColors;

    return Scaffold(
      bottomNavigationBar: const SafeArea(
        top: false,
        child: AppDisclaimerFooter(),
      ),
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: Text(
          AppStrings.rehberTitle,
          style: AppTypography.screenTitle(scheme.onSurface),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.s4),
        children: [
          Text(
            AppStrings.rehberIntro,
            style: AppTypography.body(scheme.onSurface),
          ),
          const SizedBox(height: AppSpacing.s4),
          _PurityTable(colors: colors, scheme: scheme),
          const SizedBox(height: AppSpacing.s4),
          _Section(title: 'Ayar nedir?', body: AppStrings.rehberAyarBody),
          _Section(title: 'Milyem nedir?', body: AppStrings.rehberMilyemBody),
          _Section(title: 'Has altın', body: AppStrings.rehberHasBody),
        ],
      ),
    );
  }
}

/// Ayar / milyem / açıklama tablosu.
class _PurityTable extends StatelessWidget {
  final AppColors colors;
  final ColorScheme scheme;

  const _PurityTable({required this.colors, required this.scheme});

  @override
  Widget build(BuildContext context) {
    final headerStyle = AppTypography.caption(
      colors.accent,
    ).copyWith(fontWeight: FontWeight.w700, letterSpacing: 0.4);
    final monoBold = GoogleFonts.jetBrainsMono(
      fontSize: 14,
      fontWeight: FontWeight.w600,
      color: scheme.onSurface,
      fontFeatures: const [FontFeature.tabularFigures()],
    );

    return Container(
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: colors.divider, width: 1),
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s4,
        vertical: AppSpacing.s2,
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.s2),
            child: Row(
              children: [
                SizedBox(
                  width: 56,
                  child: Text(AppStrings.rehberTableAyar, style: headerStyle),
                ),
                SizedBox(
                  width: 72,
                  child: Text(AppStrings.rehberTableMilyem, style: headerStyle),
                ),
                Expanded(
                  child: Text(AppStrings.rehberTableNote, style: headerStyle),
                ),
              ],
            ),
          ),
          for (final k in GoldPurity.table)
            Container(
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: colors.divider)),
              ),
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.s3),
              child: Row(
                children: [
                  SizedBox(
                    width: 56,
                    child: Text('${k.ayar}', style: monoBold),
                  ),
                  SizedBox(
                    width: 72,
                    child: Text('${k.milyem}', style: monoBold),
                  ),
                  Expanded(
                    child: Text(
                      k.note,
                      style: AppTypography.body(colors.textSecondary),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// Başlık + paragraf bölümü.
class _Section extends StatelessWidget {
  final String title;
  final String body;

  const _Section({required this.title, required this.body});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppTypography.sectionTitle(scheme.onSurface)),
          const SizedBox(height: AppSpacing.s2),
          Text(body, style: AppTypography.body(scheme.onSurface)),
        ],
      ),
    );
  }
}
