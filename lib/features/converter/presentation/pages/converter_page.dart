import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/database/database.dart';
import '../../../../core/di/service_locator.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/number_format.dart';
import '../../../../shared/mock/asset_category.dart';
import '../../../../shared/widgets/stale_banner.dart';
import '../../bloc/converter_bloc.dart';
import '../widgets/asset_picker_sheet.dart';
import '../widgets/converter_field.dart';
import '../widgets/converter_swap_button.dart';

class ConverterPage extends StatelessWidget {
  const ConverterPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ConverterBloc>(
      create: (_) =>
          sl<ConverterBloc>()..add(const ConverterSubscriptionRequested()),
      child: const ConverterView(),
    );
  }
}

class ConverterView extends StatefulWidget {
  const ConverterView({super.key});

  @override
  State<ConverterView> createState() => _ConverterViewState();
}

class _ConverterViewState extends State<ConverterView> {
  // FROM alanının kaynağı — Bloc rawInput'u dönüştürmediği için (swap/asset
  // değişiminde korunur) controller tek doğruluk kaynağıdır, state'ten
  // yeniden yazılmaz (cursor zıplamasın). Bloc default'u ile aynı: '1'.
  final _amountController = TextEditingController(text: '1');

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        titleSpacing: AppSpacing.s4,
        title: Text(
          AppStrings.converterAppBarTitle,
          style: AppTypography.screenTitle(scheme.onSurface),
        ),
      ),
      body: BlocBuilder<ConverterBloc, ConverterState>(
        builder: (context, state) {
          return switch (state) {
            ConverterInitial() || ConverterLoading() => const Center(
              child: CircularProgressIndicator(),
            ),
            ConverterError(:final message) => _ErrorBody(message: message),
            ConverterLoaded() => _LoadedBody(
              state: state,
              amountController: _amountController,
            ),
          };
        },
      ),
    );
  }
}

class _LoadedBody extends StatelessWidget {
  final ConverterLoaded state;
  final TextEditingController amountController;

  const _LoadedBody({required this.state, required this.amountController});

  Future<void> _openPicker(BuildContext context, {required bool isFrom}) async {
    final bloc = context.read<ConverterBloc>();
    final selected = await AssetPickerSheet.show(
      context,
      assets: state.assets,
      selectedId: isFrom ? state.fromAssetId : state.toAssetId,
      excludeId: isFrom ? state.toAssetId : state.fromAssetId,
    );
    if (selected == null) return;
    bloc.add(
      isFrom
          ? ConverterFromAssetChanged(assetId: selected)
          : ConverterToAssetChanged(assetId: selected),
    );
  }

  @override
  Widget build(BuildContext context) {
    final assetById = {for (final a in state.assets) a.id: a};
    final fromAsset = assetById[state.fromAssetId];
    final toAsset = assetById[state.toAssetId];
    // Seed her iki varsayılanı da içerir; teorik null'da güvenli çıkış.
    if (fromAsset == null || toAsset == null) {
      return const _ErrorBody(message: 'Varlık bulunamadı');
    }

    final resultText = state.result == null
        ? AppStrings.converterEmptyResult
        : formatAmount(state.result!);

    return Column(
      children: [
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          child: state.isStale
              ? StaleBanner(
                  key: const ValueKey('stale-banner'),
                  lastUpdate: _lastUpdate(),
                  onRefresh: () => context.read<ConverterBloc>().add(
                    const ConverterSubscriptionRequested(),
                  ),
                )
              : const SizedBox(
                  key: ValueKey('no-banner'),
                  width: double.infinity,
                ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.s4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ConverterField(
                  label: AppStrings.converterAmountFieldLabel,
                  assetName: fromAsset.shortName,
                  isGold: fromAsset.category == AssetCategory.gold,
                  controller: amountController,
                  onChanged: (raw) => context.read<ConverterBloc>().add(
                    ConverterAmountChanged(rawInput: raw),
                  ),
                  onAssetTap: () => _openPicker(context, isFrom: true),
                ),
                const SizedBox(height: 9),
                Center(
                  child: ConverterSwapButton(
                    onTap: () => context.read<ConverterBloc>().add(
                      const ConverterSwapped(),
                    ),
                  ),
                ),
                const SizedBox(height: 9),
                ConverterField(
                  label: AppStrings.converterResultFieldLabel,
                  assetName: toAsset.shortName,
                  isGold: toAsset.category == AssetCategory.gold,
                  value: resultText,
                  onAssetTap: () => _openPicker(context, isFrom: false),
                ),
                const SizedBox(height: 14),
                _RateLine(state: state, from: fromAsset, to: toAsset),
              ],
            ),
          ),
        ),
      ],
    );
  }

  DateTime _lastUpdate() {
    final f = state.priceMap[state.fromAssetId]?.updatedAt;
    final t = state.priceMap[state.toAssetId]?.updatedAt;
    if (f == null) return t ?? DateTime.now();
    if (t == null) return f;
    return f.isBefore(t) ? f : t; // daha eski (temkinli)
  }
}

/// Kur açıklama satırı: `1 Gram = 129,49 USD · 14:32`.
class _RateLine extends StatelessWidget {
  final ConverterLoaded state;
  final Asset from;
  final Asset to;

  const _RateLine({required this.state, required this.from, required this.to});

  static final _timeFmt = DateFormat('HH:mm');

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    double? sellOf(String id) =>
        id == ConverterBloc.tryAssetId ? 1.0 : state.priceMap[id]?.sell;

    final fromSell = sellOf(from.id);
    final toSell = sellOf(to.id);
    if (fromSell == null || toSell == null || toSell == 0) {
      return const SizedBox.shrink();
    }

    final rate = fromSell / toSell;
    final ts =
        state.priceMap[from.id]?.updatedAt ?? state.priceMap[to.id]?.updatedAt;
    final timeSuffix = ts != null ? ' · ${_timeFmt.format(ts)}' : '';

    return Text(
      '1 ${from.shortName} = ${formatAmount(rate)} ${to.shortName}$timeSuffix',
      style: AppTypography.caption(
        colors.textSecondary,
      ).copyWith(fontWeight: FontWeight.w500),
      textAlign: TextAlign.center,
    );
  }
}

class _ErrorBody extends StatelessWidget {
  final String message;

  const _ErrorBody({required this.message});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final scheme = Theme.of(context).colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.s6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              AppStrings.pricesErrorTitle,
              style: AppTypography.sectionTitle(scheme.onSurface),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.s2),
            Text(
              message,
              style: AppTypography.caption(colors.textSecondary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.s4),
            FilledButton(
              onPressed: () => context.read<ConverterBloc>().add(
                const ConverterSubscriptionRequested(),
              ),
              child: const Text(AppStrings.pricesErrorRetry),
            ),
          ],
        ),
      ),
    );
  }
}
