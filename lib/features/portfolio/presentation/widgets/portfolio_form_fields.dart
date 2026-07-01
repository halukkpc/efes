import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_theme.dart';

/// Ekle/Düzenle sheet'lerinin paylaştığı sayısal alan + tr-sayı yardımcıları.

/// tr girdisini double'a çevirir. Kabul: `10`, `10,5`, `3.000,50`, `10.5`.
/// Kural (tr): `.` binlik, `,` ondalık. Yalnız `.` varsa ondalık kabul edilir
/// (uluslararası yazım için hoşgörü). Boş/parse edilemezse null döner.
double? parsePortfolioNumber(String raw) {
  var s = raw.trim();
  if (s.isEmpty) return null;
  final hasComma = s.contains(',');
  final hasDot = s.contains('.');
  if (hasComma && hasDot) {
    s = s.replaceAll('.', '').replaceAll(',', '.'); // . binlik, , ondalık
  } else if (hasComma) {
    s = s.replaceAll(',', '.');
  }
  return double.tryParse(s);
}

/// Düzenleme ön-doldurması için sade tr metin: `3000` / `10,5` (binlik ayırıcı yok).
String formatPortfolioNumberInput(double v) {
  if (v == v.roundToDouble()) return v.toStringAsFixed(0);
  return v.toString().replaceAll('.', ',');
}

/// Sayısal para/miktar girişi — ondalık klavye, tabular monospace metin.
/// Validator: parse edilemez ya da ≤0 ise [errorText] döner.
class PortfolioNumberField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String errorText;

  const PortfolioNumberField({
    super.key,
    required this.controller,
    required this.label,
    required this.errorText,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final scheme = Theme.of(context).colorScheme;

    return TextFormField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
      style: GoogleFonts.jetBrainsMono(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: scheme.onSurface,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: AppTypography.caption(colors.textSecondary),
        filled: true,
        fillColor: scheme.surface,
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          borderSide: BorderSide(color: colors.divider),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          borderSide: BorderSide(color: colors.accent, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          borderSide: BorderSide(color: scheme.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          borderSide: BorderSide(color: scheme.error, width: 1.5),
        ),
      ),
      validator: (value) {
        final parsed = parsePortfolioNumber(value ?? '');
        if (parsed == null || parsed <= 0) return errorText;
        return null;
      },
    );
  }
}

/// Ekle/Düzenle sheet'lerinin ortak kabuğu: sürükleme tutamacı, başlık,
/// içerik ve Kaydet/İptal butonları. Klavye açılınca içerik yukarı kayar.
class PortfolioSheetScaffold extends StatelessWidget {
  final String title;
  final List<Widget> children;
  final VoidCallback onSave;

  const PortfolioSheetScaffold({
    super.key,
    required this.title,
    required this.children,
    required this.onSave,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final scheme = Theme.of(context).colorScheme;

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.s4,
            AppSpacing.s3,
            AppSpacing.s4,
            AppSpacing.s4,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Sürükleme tutamacı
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
              Text(title, style: AppTypography.sectionTitle(scheme.onSurface)),
              const SizedBox(height: AppSpacing.s4),
              ...children,
              const SizedBox(height: AppSpacing.s6),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(context).maybePop(),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        side: BorderSide(color: colors.divider),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppRadius.lg),
                        ),
                      ),
                      child: Text(
                        AppStrings.actionCancel,
                        style: AppTypography.button(colors.textSecondary),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.s3),
                  Expanded(
                    child: FilledButton(
                      onPressed: onSave,
                      style: FilledButton.styleFrom(
                        backgroundColor: colors.accent,
                        foregroundColor: scheme.onPrimary,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppRadius.lg),
                        ),
                      ),
                      child: Text(
                        AppStrings.actionSave,
                        style: AppTypography.button(scheme.onPrimary),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
