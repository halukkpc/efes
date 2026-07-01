import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/database/database.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/mock/asset_category.dart';

/// Çevirici varlık seçici — ALTIN / DÖVİZ başlıklı gruplu çipler.
/// Çipe dokununca seçilen assetId ile kapanır. [excludeId] (karşı taraf)
/// listeden çıkarılır → FROM == TO seçilemez.
class AssetPickerSheet extends StatelessWidget {
  final List<Asset> assets;
  final String? selectedId;
  final String? excludeId;

  const AssetPickerSheet({
    super.key,
    required this.assets,
    this.selectedId,
    this.excludeId,
  });

  /// Seçilen assetId'yi döndürür (kapatılırsa null).
  static Future<String?> show(
    BuildContext context, {
    required List<Asset> assets,
    String? selectedId,
    String? excludeId,
  }) {
    final scheme = Theme.of(context).colorScheme;
    return showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: scheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppRadius.xxl),
        ),
      ),
      builder: (_) => AssetPickerSheet(
        assets: assets,
        selectedId: selectedId,
        excludeId: excludeId,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final scheme = Theme.of(context).colorScheme;

    final visible = assets.where((a) => a.id != excludeId).toList();
    final gold = visible
        .where((a) => a.category == AssetCategory.gold)
        .toList();
    final currency = visible
        .where((a) => a.category == AssetCategory.currency)
        .toList();

    Widget group(String header, List<Asset> list) {
      if (list.isEmpty) return const SizedBox.shrink();
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.s2),
            child: Text(
              header,
              style: AppTypography.caption(
                colors.textSecondary,
              ).copyWith(letterSpacing: 0.6),
            ),
          ),
          Wrap(
            spacing: AppSpacing.s2,
            runSpacing: AppSpacing.s2,
            children: [
              for (final a in list)
                _AssetChip(
                  label: a.shortName,
                  selected: a.id == selectedId,
                  onTap: () => Navigator.of(context).pop(a.id),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.s4),
        ],
      );
    }

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.s4,
          AppSpacing.s3,
          AppSpacing.s4,
          AppSpacing.s4,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: AppSpacing.s4),
                decoration: BoxDecoration(
                  color: colors.divider,
                  borderRadius: BorderRadius.circular(AppRadius.full),
                ),
              ),
            ),
            Text(
              AppStrings.converterSelectAssetTitle,
              style: AppTypography.sectionTitle(scheme.onSurface),
            ),
            const SizedBox(height: AppSpacing.s4),
            group(AppStrings.sectionGold, gold),
            group(AppStrings.sectionCurrency, currency),
          ],
        ),
      ),
    );
  }
}

class _AssetChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _AssetChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final scheme = Theme.of(context).colorScheme;

    return Material(
      color: selected ? colors.accent.withValues(alpha: 0.14) : scheme.surface,
      borderRadius: BorderRadius.circular(AppRadius.sm),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.sm),
            border: Border.all(
              color: selected ? colors.accent : colors.divider,
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Text(
            label,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: selected ? colors.accent : scheme.onSurface,
            ),
          ),
        ),
      ),
    );
  }
}
