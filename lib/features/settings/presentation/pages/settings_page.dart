import 'package:flutter/material.dart';

import '../../../../core/constants/app_icons.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/di/service_locator.dart';
import '../../../../core/navigation/app_transitions.dart';
import '../../../../core/settings/settings_controller.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/app_disclaimer_footer.dart';
import '../../../bozdurma/presentation/pages/rehber_page.dart';
import '../../../contact/presentation/pages/contact_page.dart';
import '../../../prices/data/price_repository.dart';
import 'privacy_page.dart';

/// Ayarlar ekranı (v1): Görünüm (tema) · Veri (yenileme sıklığı) · Hakkında.
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  static const _appVersion = '1.0.0';

  /// (saniye, etiket) — yenileme sıklığı seçenekleri.
  static const _refreshOptions = <(int, String)>[
    (15, AppStrings.refresh15),
    (30, AppStrings.refresh30),
    (60, AppStrings.refresh60),
  ];

  static String _themeLabel(ThemeMode mode) => switch (mode) {
    ThemeMode.dark => AppStrings.themeDark,
    ThemeMode.light => AppStrings.themeLight,
    ThemeMode.system => AppStrings.themeSystem,
  };

  @override
  Widget build(BuildContext context) {
    final settings = sl<SettingsController>();
    final scheme = Theme.of(context).colorScheme;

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
          AppStrings.settingsTitle,
          style: AppTypography.screenTitle(scheme.onSurface),
        ),
      ),
      body: ListenableBuilder(
        listenable: settings,
        builder: (context, _) => ListView(
          children: [
            _SectionHeader(AppStrings.contactSectionStore),
            ListTile(
              leading: Icon(AppIcons.store, color: context.appColors.accent),
              title: const Text(AppStrings.settingsContact),
              trailing: const Icon(Icons.chevron_right),
              onTap: () =>
                  Navigator.of(context).push(appPageRoute(const ContactPage())),
            ),
            _SectionHeader(AppStrings.settingsAppearance),
            RadioGroup<ThemeMode>(
              groupValue: settings.themeMode,
              onChanged: (m) {
                if (m != null) settings.themeMode = m;
              },
              child: Column(
                children: [
                  for (final mode in ThemeMode.values)
                    RadioListTile<ThemeMode>(
                      value: mode,
                      title: Text(_themeLabel(mode)),
                    ),
                ],
              ),
            ),
            _SectionHeader(AppStrings.settingsData),
            RadioGroup<int>(
              groupValue: settings.refreshInterval.inSeconds,
              onChanged: (s) {
                if (s == null) return;
                final interval = Duration(seconds: s);
                settings.refreshInterval = interval;
                // Timer'ı canlı yeniden başlat (idempotent).
                sl<PriceRepository>().startAutoRefresh(interval: interval);
              },
              child: Column(
                children: [
                  for (final (seconds, label) in _refreshOptions)
                    RadioListTile<int>(value: seconds, title: Text(label)),
                ],
              ),
            ),
            _SectionHeader(AppStrings.settingsAbout),
            ListTile(
              leading: Icon(AppIcons.bookOpen, color: context.appColors.accent),
              title: const Text(AppStrings.rehberTitle),
              trailing: const Icon(Icons.chevron_right),
              onTap: () =>
                  Navigator.of(context).push(appPageRoute(const RehberPage())),
            ),
            ListTile(
              title: const Text(AppStrings.settingsVersion),
              trailing: Text(
                _appVersion,
                style: AppTypography.body(context.appColors.textSecondary),
              ),
            ),
            const ListTile(
              title: Text(AppStrings.settingsDataSource),
              subtitle: Text('finance.truncgil.com'),
              trailing: Text('Truncgil'),
            ),
            ListTile(
              title: const Text(AppStrings.settingsPrivacy),
              trailing: const Icon(Icons.chevron_right),
              onTap: () =>
                  Navigator.of(context).push(appPageRoute(const PrivacyPage())),
            ),
            ListTile(
              title: const Text(AppStrings.settingsLicenses),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => showLicensePage(
                context: context,
                applicationName: AppStrings.appTitle,
                applicationVersion: _appVersion,
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.s4),
              child: Text(
                AppStrings.settingsDisclaimer,
                style: AppTypography.caption(context.appColors.textSecondary),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Bölüm başlığı — accent renkli, küçük büyük harf etiketi.
class _SectionHeader extends StatelessWidget {
  final String label;

  const _SectionHeader(this.label);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.s4,
        AppSpacing.s4,
        AppSpacing.s4,
        AppSpacing.s2,
      ),
      child: Text(
        label,
        style: AppTypography.caption(
          context.appColors.accent,
        ).copyWith(fontWeight: FontWeight.w700, letterSpacing: 0.6),
      ),
    );
  }
}
