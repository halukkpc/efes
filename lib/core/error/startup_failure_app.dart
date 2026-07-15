import 'package:flutter/material.dart';

import '../constants/app_icons.dart';
import '../constants/app_strings.dart';
import '../theme/app_theme.dart';

/// Açılış hazırlığı (DI kurulumu, DB tohumlama, ayar yükleme) başarısız
/// olduğunda `EfesApp` yerine gösterilen son çare uygulaması.
///
/// Bilinçli olarak hiçbir servise bağımlı DEĞİL — `sl<>` okumaz,
/// `SettingsController`'a bakmaz; tam da onlar patladığı için buradayız.
/// Bu yüzden tema `themeMode` ayarından değil, cihazın sistem temasından gelir.
class StartupFailureApp extends StatelessWidget {
  const StartupFailureApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppStrings.appTitle,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      locale: const Locale('tr', 'TR'),
      home: const _StartupFailureScreen(),
    );
  }
}

class _StartupFailureScreen extends StatelessWidget {
  const _StartupFailureScreen();

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.s8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(AppIcons.staleWarning, size: 48, color: colors.neutral),
              const SizedBox(height: AppSpacing.s6),
              Text(
                AppStrings.startupErrorTitle,
                textAlign: TextAlign.center,
                style: AppTypography.sectionTitle(scheme.onSurface),
              ),
              const SizedBox(height: AppSpacing.s3),
              Text(
                AppStrings.startupErrorBody,
                textAlign: TextAlign.center,
                style: AppTypography.body(colors.textSecondary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
