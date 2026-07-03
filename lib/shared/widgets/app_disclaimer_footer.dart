import 'package:flutter/material.dart';

import '../../core/constants/app_strings.dart';
import '../../core/theme/app_theme.dart';

/// Her ekranın (açılış hariç) en altında görünen mağaza bilgilendirme şeridi.
///
/// SafeArea İÇERMEZ — kullanım yerine göre ayarlanır: RootShell'de alt
/// navigasyonun üstünde (nav zaten alt çentiği tüketir), alt sayfalarda ise
/// `SafeArea(top: false, ...)` ile sarılarak `bottomNavigationBar` olarak.
class AppDisclaimerFooter extends StatelessWidget {
  const AppDisclaimerFooter({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        border: Border(top: BorderSide(color: colors.divider, width: 1)),
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s4,
        vertical: AppSpacing.s2,
      ),
      child: Text(
        AppStrings.storeDisclaimer,
        textAlign: TextAlign.center,
        style: AppTypography.caption(colors.textSecondary),
      ),
    );
  }
}
