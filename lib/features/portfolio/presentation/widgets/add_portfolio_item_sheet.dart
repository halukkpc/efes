import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/database/database.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/mock/asset_category.dart';
import 'portfolio_form_fields.dart';

/// Portföye yeni kalem ekleme sheet'i. Bloc bilmez — [onSubmit] callback'iyle
/// veriyi geri verir; DB yazımı çağıran (PortfolioBloc) tarafında yapılır.
class AddPortfolioItemSheet extends StatefulWidget {
  final List<Asset> assets;
  final void Function(String assetId, double amount, double avgCostTry)
  onSubmit;

  const AddPortfolioItemSheet({
    super.key,
    required this.assets,
    required this.onSubmit,
  });

  /// tr köşe yarıçaplı, klavye-uyumlu modal olarak açar.
  static Future<void> show(
    BuildContext context, {
    required List<Asset> assets,
    required void Function(String assetId, double amount, double avgCostTry)
    onSubmit,
  }) {
    final scheme = Theme.of(context).colorScheme;
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: scheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppRadius.xxl),
        ),
      ),
      builder: (_) => AddPortfolioItemSheet(assets: assets, onSubmit: onSubmit),
    );
  }

  @override
  State<AddPortfolioItemSheet> createState() => _AddPortfolioItemSheetState();
}

class _AddPortfolioItemSheetState extends State<AddPortfolioItemSheet> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _costController = TextEditingController();
  String? _selectedAssetId;
  bool _assetErrorShown = false;

  @override
  void dispose() {
    _amountController.dispose();
    _costController.dispose();
    super.dispose();
  }

  void _submit() {
    final formOk = _formKey.currentState?.validate() ?? false;
    final assetOk = _selectedAssetId != null;
    if (!assetOk) setState(() => _assetErrorShown = true);
    if (!formOk || !assetOk) return;

    final amount = parsePortfolioNumber(_amountController.text)!;
    final cost = parsePortfolioNumber(_costController.text)!;
    widget.onSubmit(_selectedAssetId!, amount, cost);
    Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: PortfolioSheetScaffold(
        title: AppStrings.addPortfolioItemTitle,
        onSave: _submit,
        children: [
          _AssetPicker(
            assets: widget.assets,
            selectedId: _selectedAssetId,
            showError: _assetErrorShown && _selectedAssetId == null,
            onSelect: (id) => setState(() {
              _selectedAssetId = id;
              _assetErrorShown = false;
            }),
          ),
          const SizedBox(height: AppSpacing.s4),
          PortfolioNumberField(
            controller: _amountController,
            label: AppStrings.fieldAmountLabel,
            errorText: AppStrings.validationInvalidAmount,
          ),
          const SizedBox(height: AppSpacing.s3),
          PortfolioNumberField(
            controller: _costController,
            label: AppStrings.fieldAvgCostLabel,
            errorText: AppStrings.validationInvalidCost,
          ),
        ],
      ),
    );
  }
}

/// ALTIN / DÖVİZ başlıklarıyla gruplanmış seçilebilir varlık çipleri.
class _AssetPicker extends StatelessWidget {
  final List<Asset> assets;
  final String? selectedId;
  final bool showError;
  final ValueChanged<String> onSelect;

  const _AssetPicker({
    required this.assets,
    required this.selectedId,
    required this.showError,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final scheme = Theme.of(context).colorScheme;

    final gold = assets.where((a) => a.category == AssetCategory.gold).toList();
    final currency = assets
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
                  onTap: () => onSelect(a.id),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.s3),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppStrings.fieldAssetLabel,
          style: AppTypography.caption(colors.textSecondary),
        ),
        const SizedBox(height: AppSpacing.s2),
        group(AppStrings.sectionGold, gold),
        group(AppStrings.sectionCurrency, currency),
        if (showError)
          Text(
            AppStrings.validationSelectAsset,
            style: AppTypography.caption(scheme.error),
          ),
      ],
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
