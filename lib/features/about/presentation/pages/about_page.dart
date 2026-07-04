import 'package:flutter/material.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/navigation/app_transitions.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/shop_info_cards.dart';
import '../../../settings/presentation/pages/privacy_page.dart';

/// Hakkında sekmesi — Efes Kuyumculuk hakkında kısa tanıtım + mağaza bilgileri
/// (konum, telefon, WhatsApp, Instagram, çalışma saatleri).
///
/// Alt navigasyonun 4. sekmesi. Kök sekme olduğundan geri oku yok; marka şeridi
/// ve alt bilgilendirme şeridi RootShell tarafından sağlanır.
class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Text(
          AppStrings.aboutTitle,
          style: AppTypography.screenTitle(scheme.onSurface),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.s4),
        children: const [
          _IntroCard(),
          SizedBox(height: AppSpacing.s3),
          ShopInfoCards(),
          SizedBox(height: AppSpacing.s3),
          _LegalRow(),
        ],
      ),
    );
  }
}

/// Sayfanın en altındaki küçük yasal satır: "Gizlilik · Açık kaynak
/// lisansları". Ayarlar sayfası kaldırıldığı için Play'in istediği gizlilik
/// metni ve lisanslara buradan ulaşılır — göze batmayan, ortalanmış linkler.
class _LegalRow extends StatelessWidget {
  const _LegalRow();

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final linkStyle = AppTypography.caption(colors.textSecondary);

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        TextButton(
          onPressed: () =>
              Navigator.of(context).push(appPageRoute(const PrivacyPage())),
          child: Text(AppStrings.settingsPrivacy, style: linkStyle),
        ),
        Text('·', style: linkStyle),
        TextButton(
          onPressed: () => showLicensePage(
            context: context,
            applicationName: AppStrings.appTitle,
          ),
          child: Text(AppStrings.settingsLicenses, style: linkStyle),
        ),
      ],
    );
  }
}

/// Tanıtım kartı — "Hakkımızda" başlığı + Efes Kuyumculuk açıklaması.
class _IntroCard extends StatelessWidget {
  const _IntroCard();

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final scheme = Theme.of(context).colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.s4),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: colors.divider, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppStrings.aboutHeading,
            style: AppTypography.sectionTitle(scheme.onSurface),
          ),
          const SizedBox(height: AppSpacing.s2),
          Text(
            AppStrings.aboutBody,
            style: AppTypography.body(colors.textSecondary),
          ),
        ],
      ),
    );
  }
}
