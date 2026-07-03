import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_icons.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/database/database.dart';
import '../../../../core/di/service_locator.dart';
import '../../../../core/navigation/app_transitions.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../prices/presentation/widgets/price_section_header.dart';
import '../../../prices/presentation/widgets/price_skeleton_row.dart';
import '../../../settings/presentation/pages/settings_page.dart';
import '../../bloc/portfolio_bloc.dart';
import '../widgets/add_portfolio_item_sheet.dart';
import '../widgets/edit_portfolio_item_sheet.dart';
import '../widgets/empty_portfolio_view.dart';
import '../widgets/portfolio_item_row.dart';
import '../widgets/portfolio_summary_card.dart';

/// AddSheet aç → onSubmit'te PortfolioItemAdded dispatch.
void _openAddSheet(BuildContext context, List<Asset> assets) {
  final bloc = context.read<PortfolioBloc>();
  AddPortfolioItemSheet.show(
    context,
    assets: assets,
    onSubmit: (assetId, amount, cost) => bloc.add(
      PortfolioItemAdded(assetId: assetId, amount: amount, avgCostTry: cost),
    ),
  );
}

/// EditSheet aç → onSubmit'te PortfolioItemUpdated dispatch (assetId sabit).
void _openEditSheet(BuildContext context, Asset asset, PortfolioItem item) {
  final bloc = context.read<PortfolioBloc>();
  EditPortfolioItemSheet.show(
    context,
    asset: asset,
    item: item,
    onSubmit: (amount, cost) => bloc.add(
      PortfolioItemUpdated(id: item.id, amount: amount, avgCostTry: cost),
    ),
  );
}

/// Sil → SnackBar "Kalem silindi · Geri Al". Geri Al: orijinal veriyle yeniden
/// ekle (yeni autoincrement id + taze addedAt — görsel tutarlılık için yeterli).
void _deleteWithUndo(BuildContext context, PortfolioItem item) {
  final bloc = context.read<PortfolioBloc>();
  final messenger = ScaffoldMessenger.of(context);
  bloc.add(PortfolioItemDeleted(id: item.id));
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(
    SnackBar(
      content: const Text(AppStrings.portfolioItemDeleted),
      action: SnackBarAction(
        label: AppStrings.undo,
        onPressed: () => bloc.add(
          PortfolioItemAdded(
            assetId: item.assetId,
            amount: item.amount,
            avgCostTry: item.avgCostTry,
          ),
        ),
      ),
    ),
  );
}

class PortfolioPage extends StatelessWidget {
  const PortfolioPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<PortfolioBloc>(
      create: (_) =>
          sl<PortfolioBloc>()..add(const PortfolioSubscriptionRequested()),
      child: const PortfolioView(),
    );
  }
}

class PortfolioView extends StatelessWidget {
  const PortfolioView({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        titleSpacing: AppSpacing.s4,
        title: Text(
          AppStrings.portfolioAppBarTitle,
          style: AppTypography.screenTitle(scheme.onSurface),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.s4),
            child: GestureDetector(
              onTap: () => Navigator.of(
                context,
              ).push(appPageRoute(const SettingsPage())),
              child: _IconButton(icon: AppIcons.settings, colors: colors),
            ),
          ),
        ],
      ),
      body: BlocBuilder<PortfolioBloc, PortfolioState>(
        builder: (context, state) {
          return switch (state) {
            PortfolioInitial() || PortfolioLoading() => const _LoadingBody(),
            PortfolioError(:final message) => _ErrorBody(message: message),
            PortfolioLoaded(:final assets, :final items) when items.isEmpty =>
              EmptyPortfolioView(
                onAddPressed: () => _openAddSheet(context, assets),
              ),
            PortfolioLoaded(
              :final assets,
              :final items,
              :final priceMap,
              :final totalValueTry,
              :final totalCostTry,
              :final todayChangeTry,
            ) =>
              _LoadedBody(
                assets: assets,
                items: items,
                priceMap: priceMap,
                totalValue: totalValueTry,
                totalCost: totalCostTry,
                profitLoss: todayChangeTry,
              ),
          };
        },
      ),
      // FAB yalnız dolu portföyde — boş durumda EmptyView'ın kendi CTA'sı var.
      floatingActionButton: BlocBuilder<PortfolioBloc, PortfolioState>(
        builder: (context, state) {
          if (state is! PortfolioLoaded || state.items.isEmpty) {
            return const SizedBox.shrink();
          }
          final assets = state.assets;
          return FloatingActionButton(
            onPressed: () => _openAddSheet(context, assets),
            backgroundColor: colors.accent,
            foregroundColor: scheme.onPrimary,
            tooltip: AppStrings.addPortfolioItemTitle,
            child: const Icon(AppIcons.add),
          );
        },
      ),
    );
  }
}

/// Dolu portföy — özet kart + kalem listesi.
class _LoadedBody extends StatelessWidget {
  final List<Asset> assets;
  final List<PortfolioItem> items;
  final Map<String, PriceQuote> priceMap;
  final double totalValue;
  final double totalCost;
  final double profitLoss;

  const _LoadedBody({
    required this.assets,
    required this.items,
    required this.priceMap,
    required this.totalValue,
    required this.totalCost,
    required this.profitLoss,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final scheme = Theme.of(context).colorScheme;

    final assetById = {for (final a in assets) a.id: a};
    final plPercent = totalCost > 0 ? profitLoss / totalCost * 100 : 0.0;

    final rows = <Widget>[];
    for (final item in items) {
      final asset = assetById[item.assetId];
      if (asset == null) continue; // seed'de yok — atla (crash yok)
      if (rows.isNotEmpty) {
        rows.add(Container(height: 1, color: colors.divider));
      }
      rows.add(
        PortfolioItemRow(
          asset: asset,
          quote: priceMap[item.assetId],
          item: item,
          onTap: () => _openEditSheet(context, asset, item),
          onLongPress: () => _deleteWithUndo(context, item),
        ),
      );
    }

    return ListView(
      children: [
        PortfolioSummaryCard(
          totalValue: totalValue,
          totalCost: totalCost,
          profitLoss: profitLoss,
          profitLossPercent: plPercent,
        ),
        PriceSectionHeader(AppStrings.portfolioMyAssets),
        _CardShell(
          dividerColor: colors.divider,
          scheme: scheme,
          children: rows,
        ),
      ],
    );
  }
}

/// Yükleniyor — özet kart placeholder + soluk kalem satırları.
class _LoadingBody extends StatelessWidget {
  const _LoadingBody();

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final scheme = Theme.of(context).colorScheme;

    return ListView(
      children: [
        const _SummarySkeleton(),
        PriceSectionHeader(AppStrings.portfolioMyAssets),
        _CardShell(
          dividerColor: colors.divider,
          scheme: scheme,
          children: [
            for (int i = 0; i < 3; i++) ...[
              if (i > 0) Container(height: 1, color: colors.divider),
              const PriceSkeletonRow(),
            ],
          ],
        ),
      ],
    );
  }
}

/// Hata — DB stream'i ya da asset yüklemesi başarısız.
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
            Icon(AppIcons.staleWarning, color: colors.stale, size: 40),
            const SizedBox(height: AppSpacing.s4),
            Text(
              AppStrings.portfolioErrorTitle,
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
              onPressed: () => context.read<PortfolioBloc>().add(
                const PortfolioSubscriptionRequested(),
              ),
              child: const Text(AppStrings.pricesErrorRetry),
            ),
          ],
        ),
      ),
    );
  }
}

/// Kalem listesini saran kart kabuğu.
class _CardShell extends StatelessWidget {
  final Color dividerColor;
  final ColorScheme scheme;
  final List<Widget> children;

  const _CardShell({
    required this.dividerColor,
    required this.scheme,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s4,
        vertical: AppSpacing.s2,
      ),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: dividerColor, width: 1),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.xl),
        child: Column(children: children),
      ),
    );
  }
}

/// Büyük özet kartı placeholder'ı (soluk barlar).
class _SummarySkeleton extends StatelessWidget {
  const _SummarySkeleton();

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final scheme = Theme.of(context).colorScheme;
    final bar = colors.textSecondary.withValues(alpha: 0.14);

    Widget block(double w, double h) => Container(
      width: w,
      height: h,
      decoration: BoxDecoration(
        color: bar,
        borderRadius: BorderRadius.circular(4),
      ),
    );

    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s4,
        vertical: AppSpacing.s3,
      ),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: colors.divider, width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            block(120, 12),
            const SizedBox(height: 12),
            block(200, 34),
            const SizedBox(height: 14),
            block(90, 22),
            const SizedBox(height: 16),
            Container(height: 1, color: colors.divider),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(child: block(80, 14)),
                Expanded(child: block(80, 14)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _IconButton extends StatelessWidget {
  final IconData icon;
  final AppColors colors;

  const _IconButton({required this.icon, required this.colors});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: colors.controlSurface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: colors.divider, width: 1),
      ),
      child: Icon(icon, size: 20, color: colors.textSecondary),
    );
  }
}
