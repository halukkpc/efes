import 'package:flutter/material.dart';

import '../../../../core/constants/app_icons.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/mock/asset_category.dart';
import '../../../../shared/mock/mock_data.dart';
import '../../../../shared/widgets/live_status_indicator.dart';
import '../widgets/price_row.dart';
import '../widgets/price_section_header.dart';

class PricesPage extends StatelessWidget {
  const PricesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final scheme = Theme.of(context).colorScheme;

    final goldAssets = kAssets
        .where((a) => a.category == AssetCategory.gold)
        .toList();
    final currencyAssets = kAssets
        .where((a) => a.category == AssetCategory.currency)
        .toList();

    // Tüm kotalar aynı updatedAt'a sahip — herhangi birinden al
    final lastUpdate = kQuotes.first.updatedAt;

    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(80),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.s4,
              vertical: AppSpacing.s4,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      AppStrings.pricesAppBarTitle,
                      style: AppTypography.screenTitle(scheme.onSurface),
                    ),
                    const SizedBox(height: 4),
                    LiveStatusIndicator(lastUpdate: lastUpdate),
                  ],
                ),
                const Spacer(),
                _AppBarIconButton(icon: AppIcons.search, colors: colors),
                const SizedBox(width: AppSpacing.s2),
                _AppBarIconButton(icon: AppIcons.settings, colors: colors),
              ],
            ),
          ),
        ),
      ),
      body: ListView(
        children: [
          _PriceCard(
            header: AppStrings.sectionGold,
            assets: goldAssets,
            dividerColor: colors.divider,
            scheme: scheme,
          ),
          _PriceCard(
            header: AppStrings.sectionCurrency,
            assets: currencyAssets,
            dividerColor: colors.divider,
            scheme: scheme,
          ),
        ],
      ),
    );
  }
}

/// AppBar sağındaki 40×40 ikon butonu.
class _AppBarIconButton extends StatelessWidget {
  final IconData icon;
  final AppColors colors;

  const _AppBarIconButton({required this.icon, required this.colors});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: const Color(0xFF1A1E25), // TODO: token'a taşınacak
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Icon(icon, size: 20, color: colors.textSecondary),
    );
  }
}

/// Varlık grubunu kapsayan kart (ALTIN / DÖVİZ).
class _PriceCard extends StatelessWidget {
  final String header;
  final List<MockAsset> assets;
  final Color dividerColor;
  final ColorScheme scheme;

  const _PriceCard({
    required this.header,
    required this.assets,
    required this.dividerColor,
    required this.scheme,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s4,
        vertical: AppSpacing.s3,
      ),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: dividerColor, width: 1),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PriceSectionHeader(header),
            for (int i = 0; i < assets.length; i++) ...[
              if (i > 0) Container(height: 1, color: dividerColor),
              PriceRow(asset: assets[i], quote: quoteFor(assets[i].id)),
            ],
          ],
        ),
      ),
    );
  }
}
