import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/constants/api_config.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/app_disclaimer_footer.dart';

/// Gizlilik metni — kişisel veri toplanmadığını açıklar (Play şartı).
///
/// Aynı metin, Play Console'un istediği herkese açık URL için worker'ın
/// `/privacy` route'unda da yayında (bkz. [_privacyUrl]) — içerik tek
/// kaynaktan ([AppStrings.privacyBody]) geldiğinden ikisi birbirinden sapmaz.
class PrivacyPage extends StatelessWidget {
  const PrivacyPage({super.key});

  static final _privacyUrl = Uri.parse('${ApiConfig.workerBaseUrl}/privacy');

  Future<void> _openOnline(BuildContext context) async {
    try {
      final ok = await launchUrl(
        _privacyUrl,
        mode: LaunchMode.externalApplication,
      );
      if (!ok && context.mounted) _showError(context);
    } catch (_) {
      if (context.mounted) _showError(context);
    }
  }

  void _showError(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text(AppStrings.contactLaunchError)),
    );
  }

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
          AppStrings.privacyTitle,
          style: AppTypography.screenTitle(scheme.onSurface),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.s4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppStrings.privacyBody,
              style: AppTypography.body(scheme.onSurface),
            ),
            const SizedBox(height: AppSpacing.s6),
            GestureDetector(
              onTap: () => _openOnline(context),
              child: Text(
                AppStrings.privacyViewOnline,
                style: AppTypography.body(
                  colors.accent,
                ).copyWith(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
