import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/database/database.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/mock/asset_category.dart';
import '../../../../shared/widgets/asset_icon.dart';
import 'portfolio_form_fields.dart';

/// Portföy kalemi düzenleme sheet'i. assetId kilitli (salt-görünüm); yalnız
/// miktar + ortalama maliyet değiştirilebilir. [onSubmit] güncel değerleri verir.
class EditPortfolioItemSheet extends StatefulWidget {
  final Asset asset;
  final PortfolioItem item;
  final void Function(double amount, double avgCostTry) onSubmit;

  const EditPortfolioItemSheet({
    super.key,
    required this.asset,
    required this.item,
    required this.onSubmit,
  });

  static Future<void> show(
    BuildContext context, {
    required Asset asset,
    required PortfolioItem item,
    required void Function(double amount, double avgCostTry) onSubmit,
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
      builder: (_) =>
          EditPortfolioItemSheet(asset: asset, item: item, onSubmit: onSubmit),
    );
  }

  @override
  State<EditPortfolioItemSheet> createState() => _EditPortfolioItemSheetState();
}

class _EditPortfolioItemSheetState extends State<EditPortfolioItemSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _amountController;
  late final TextEditingController _costController;

  @override
  void initState() {
    super.initState();
    _amountController = TextEditingController(
      text: formatPortfolioNumberInput(widget.item.amount),
    );
    _costController = TextEditingController(
      text: formatPortfolioNumberInput(widget.item.avgCostTry),
    );
  }

  @override
  void dispose() {
    _amountController.dispose();
    _costController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final amount = parsePortfolioNumber(_amountController.text)!;
    final cost = parsePortfolioNumber(_costController.text)!;
    widget.onSubmit(amount, cost);
    Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: PortfolioSheetScaffold(
        title: AppStrings.editPortfolioItemTitle,
        onSave: _submit,
        children: [
          _LockedAssetHeader(asset: widget.asset),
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

/// Kilitli varlık başlığı — ikon + isim (düzenlemede değiştirilemez).
class _LockedAssetHeader extends StatelessWidget {
  final Asset asset;

  const _LockedAssetHeader({required this.asset});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final scheme = Theme.of(context).colorScheme;
    final currencySymbol = asset.category == AssetCategory.currency
        ? asset.unit
        : '';

    return Container(
      padding: const EdgeInsets.all(AppSpacing.s3),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: colors.divider),
      ),
      child: Row(
        children: [
          AssetIcon(
            category: asset.category,
            currencySymbol: currencySymbol,
            size: 36,
          ),
          const SizedBox(width: AppSpacing.s3),
          Expanded(
            child: Text(
              asset.name,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: scheme.onSurface,
              ),
            ),
          ),
          Icon(Icons.lock_outline, size: 18, color: colors.textSecondary),
        ],
      ),
    );
  }
}
