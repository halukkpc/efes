import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/constants/app_icons.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/constants/gold_purity.dart';
import '../../../../core/database/database.dart';
import '../../../../core/di/service_locator.dart';
import '../../../../core/navigation/app_transitions.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/number_format.dart';
import 'rehber_page.dart';

/// Altın Bozdurma hesap makinesi — elindeki ayarlı altının tahmini TL karşılığı.
///
/// Karşılık = gram × (milyem/1000) × 24 ayar has **alış** fiyatı. Has alış,
/// müşteri altını sattığında kuyumcunun ödediği referanstır. Değer tahminidir;
/// işçilik/fire kuyumcuda düşülebilir (bkz. [AppStrings.bozdurmaNote]).
class BozdurmaPage extends StatefulWidget {
  const BozdurmaPage({super.key});

  @override
  State<BozdurmaPage> createState() => _BozdurmaPageState();
}

class _BozdurmaPageState extends State<BozdurmaPage> {
  final _amountController = TextEditingController();
  int _ayar = 22; // varsayılan: en yaygın bozdurma ayarı

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  double? get _grams {
    final raw = _amountController.text.trim().replaceAll(',', '.');
    final v = double.tryParse(raw);
    return (v == null || v <= 0) ? null : v;
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final colors = context.appColors;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: Text(
          AppStrings.bozdurmaTitle,
          style: AppTypography.screenTitle(scheme.onSurface),
        ),
        actions: [
          IconButton(
            icon: Icon(AppIcons.bookOpen, color: colors.textSecondary),
            tooltip: AppStrings.rehberTitle,
            onPressed: () =>
                Navigator.of(context).push(appPageRoute(const RehberPage())),
          ),
        ],
      ),
      body: StreamBuilder<PriceQuote?>(
        stream: sl<PriceQuotesDao>().watchByAssetId('has_altin'),
        builder: (context, snapshot) {
          final hasBuy = snapshot.data?.buy;
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.s4),
            children: [
              _AyarSelector(
                selected: _ayar,
                onSelect: (a) => setState(() => _ayar = a),
              ),
              const SizedBox(height: AppSpacing.s4),
              TextField(
                controller: _amountController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                ],
                onChanged: (_) => setState(() {}),
                style: AppTypography.body(scheme.onSurface),
                cursorColor: colors.accent,
                decoration: InputDecoration(
                  labelText: AppStrings.bozdurmaAmountLabel,
                  hintText: AppStrings.bozdurmaAmountHint,
                  suffixText: 'gr',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.s4),
              _ResultCard(grams: _grams, ayar: _ayar, hasBuy: hasBuy),
              const SizedBox(height: AppSpacing.s3),
              Text(
                AppStrings.bozdurmaNote,
                style: AppTypography.caption(colors.textSecondary),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Ayar seçimi — 24/22/18/14/8 (ChoiceChip).
class _AyarSelector extends StatelessWidget {
  final int selected;
  final ValueChanged<int> onSelect;

  const _AyarSelector({required this.selected, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final scheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppStrings.bozdurmaAyarLabel,
          style: AppTypography.caption(colors.textSecondary),
        ),
        const SizedBox(height: AppSpacing.s2),
        Wrap(
          spacing: AppSpacing.s2,
          children: [
            for (final a in GoldPurity.ayarChoices)
              ChoiceChip(
                label: Text('$a'),
                selected: a == selected,
                showCheckmark: false,
                labelStyle: GoogleFonts.plusJakartaSans(
                  fontWeight: FontWeight.w600,
                  color: a == selected ? colors.accent : scheme.onSurface,
                ),
                selectedColor: colors.accent.withValues(alpha: 0.16),
                onSelected: (_) => onSelect(a),
              ),
          ],
        ),
      ],
    );
  }
}

/// Sonuç kartı — tahmini TL karşılığı + referans has alış fiyatı.
class _ResultCard extends StatelessWidget {
  final double? grams;
  final int ayar;
  final double? hasBuy;

  const _ResultCard({
    required this.grams,
    required this.ayar,
    required this.hasBuy,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final scheme = Theme.of(context).colorScheme;
    final milyem = GoldPurity.byAyar(ayar).milyem;

    final waiting = hasBuy == null;
    final value = (grams != null && hasBuy != null)
        ? grams! * (milyem / 1000) * hasBuy!
        : null;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: colors.divider, width: 1),
      ),
      padding: const EdgeInsets.all(AppSpacing.s4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppStrings.bozdurmaResultLabel,
            style: AppTypography.caption(colors.textSecondary),
          ),
          const SizedBox(height: AppSpacing.s2),
          Text(
            waiting
                ? AppStrings.bozdurmaWaiting
                : (value == null
                      ? AppStrings.converterEmptyResult
                      : formatTRY(value)),
            style: GoogleFonts.jetBrainsMono(
              fontSize: 30,
              fontWeight: FontWeight.w700,
              color: value != null ? colors.accent : colors.textSecondary,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: AppSpacing.s3),
          Divider(color: colors.divider, height: 1),
          const SizedBox(height: AppSpacing.s3),
          Row(
            children: [
              Text(
                '$ayar ${AppStrings.bozdurmaAyarLabel.toLowerCase()} · $milyem ${AppStrings.bozdurmaMilyemSuffix}',
                style: AppTypography.caption(colors.textSecondary),
              ),
              const Spacer(),
              if (!waiting)
                Text(
                  '${AppStrings.bozdurmaReferenceLabel}: ${formatTRY(hasBuy!)}/gr',
                  style: AppTypography.caption(colors.textSecondary),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
