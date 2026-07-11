import 'package:flutter/material.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/app_disclaimer_footer.dart';

/// Gizlilik metni — kişisel veri toplanmadığını açıklar (Play şartı).
///
/// Aynı metin, Play Console'un istediği herkese açık URL için worker'ın
/// `/privacy` route'unda da yayında — içerik tek kaynaktan
/// ([AppStrings.privacyBody]) geldiğinden ikisi birbirinden sapmaz.
class PrivacyPage extends StatelessWidget {
  const PrivacyPage({super.key});

  @override
  Widget build(BuildContext context) {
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
          ],
        ),
      ),
    );
  }
}
