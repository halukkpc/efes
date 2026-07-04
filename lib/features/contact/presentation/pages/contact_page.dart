import 'package:flutter/material.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/app_disclaimer_footer.dart';
import '../../../../shared/widgets/shop_info_cards.dart';

/// Mağaza iletişim bilgileri: konum (Haritada Aç), telefon, WhatsApp, Instagram
/// ve haftalık çalışma saatleri. İçerik [ShopInfoCards]'tan gelir (Hakkında
/// sayfasıyla ortak).
class ContactPage extends StatelessWidget {
  const ContactPage({super.key});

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
          AppStrings.contactTitle,
          style: AppTypography.screenTitle(scheme.onSurface),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.s4),
        children: const [ShopInfoCards()],
      ),
    );
  }
}
