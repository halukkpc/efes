import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/app_theme.dart';

/// Çevirici alanı — kaynak (editable) veya hedef (read-only).
///
/// [controller] verilirse alan düzenlenebilir (FROM): girişi [onChanged] ile
/// dinler. Verilmezse [value] salt-okunur gösterilir (TO — hesaplanmış sonuç).
/// Asset çipi [onAssetTap] ile seçiciyi açar; görünüm Sprint 1 ile aynı.
class ConverterField extends StatelessWidget {
  final String label;
  final String assetName;

  /// true → altın: nokta accent rengi; false → döviz: nokta textSecondary.
  final bool isGold;

  /// Çip dokunması → asset seçici.
  final VoidCallback? onAssetTap;

  /// FROM: düzenlenebilir alan. null ise [value] salt-okunur gösterilir.
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;

  /// TO: salt-okunur değer (controller null iken).
  final String? value;

  const ConverterField({
    super.key,
    required this.label,
    required this.assetName,
    required this.isGold,
    this.onAssetTap,
    this.controller,
    this.onChanged,
    this.value,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final scheme = Theme.of(context).colorScheme;
    final bg = Theme.of(context).scaffoldBackgroundColor;
    final valueStyle = AppTypography.balanceMedium(scheme.onSurface);

    final Widget valueWidget = controller != null
        ? TextField(
            controller: controller,
            onChanged: onChanged,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
            ],
            style: valueStyle,
            cursorColor: colors.accent,
            decoration: const InputDecoration(
              isDense: true,
              contentPadding: EdgeInsets.zero,
              border: InputBorder.none,
              hintText: '0',
            ),
          )
        : Text(value ?? '—', style: valueStyle);

    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: colors.divider, width: 1),
      ),
      child: Row(
        children: [
          // Sol: etiket + büyük rakam
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: colors.textSecondary,
                  ),
                ),
                const SizedBox(height: 6),
                valueWidget,
              ],
            ),
          ),
          const SizedBox(width: 12),
          // Sağ: varlık seçici çip (tıklanabilir)
          _AssetChip(
            name: assetName,
            dotColor: isGold ? colors.accent : colors.textSecondary,
            colors: colors,
            scheme: scheme,
            onTap: onAssetTap,
          ),
        ],
      ),
    );
  }
}

class _AssetChip extends StatelessWidget {
  final String name;
  final Color dotColor;
  final AppColors colors;
  final ColorScheme scheme;
  final VoidCallback? onTap;

  const _AssetChip({
    required this.name,
    required this.dotColor,
    required this.colors,
    required this.scheme,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
        decoration: BoxDecoration(
          color: const Color(
            0xFF1E222A,
          ), // TODO: token'a taşınacak (surfaceElevated)
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: colors.divider, width: 1),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // 8×8 renk noktası
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: dotColor,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
            Text(
              name,
              style: AppTypography.button(
                scheme.onSurface,
              ).copyWith(fontSize: 13),
            ),
            const SizedBox(width: 4),
            Text(
              '▾',
              style: TextStyle(fontSize: 11, color: colors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}
