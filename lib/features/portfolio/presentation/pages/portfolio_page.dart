import 'package:flutter/material.dart';

import '../../../../core/constants/app_icons.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/mock/mock_data.dart';
import '../../../../shared/mock/price_direction.dart';
import '../widgets/empty_portfolio_view.dart';
import '../widgets/portfolio_item_row.dart';
import '../widgets/portfolio_summary_card.dart';
import '../../../prices/presentation/widgets/price_section_header.dart';

class PortfolioPage extends StatelessWidget {
  const PortfolioPage({super.key});

  // `isEmpty = true` yapınca boş durum görünür — test için değiştir, sonra false'a dön.
  static const isEmpty = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final scheme = Theme.of(context).colorScheme;

    if (isEmpty) return const EmptyPortfolioView();

    // Özet hesaplamalar — kPortfolioItems + kQuotes'tan türetilir
    double totalValue = 0;
    double totalCost = 0;
    double dailyChange = 0;

    for (final item in kPortfolioItems) {
      final quote = quoteFor(item.assetId);
      final itemValue = item.amount * quote.sell;
      final itemCost = item.amount * item.avgCostTry;
      final sign = switch (quote.direction) {
        PriceDirection.up => 1.0,
        PriceDirection.down => -1.0,
        PriceDirection.flat => 0.0,
      };
      totalValue += itemValue;
      totalCost += itemCost;
      dailyChange += itemValue * (quote.changePercent / 100) * sign;
    }

    final totalChangePercent = totalCost > 0
        ? (totalValue - totalCost) / totalCost * 100
        : 0.0;
    final dailyChangePercent = (totalValue - dailyChange) > 0
        ? dailyChange / (totalValue - dailyChange) * 100
        : 0.0;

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
            child: _IconButton(icon: AppIcons.settings, colors: colors),
          ),
        ],
      ),
      body: ListView(
        children: [
          PortfolioSummaryCard(
            totalValue: totalValue,
            totalCost: totalCost,
            dailyChange: dailyChange,
            dailyChangePercent: dailyChangePercent,
            totalChangePercent: totalChangePercent,
          ),
          PriceSectionHeader(AppStrings.portfolioMyAssets),
          Container(
            margin: const EdgeInsets.symmetric(
              horizontal: AppSpacing.s4,
              vertical: AppSpacing.s2,
            ),
            decoration: BoxDecoration(
              color: scheme.surface,
              borderRadius: BorderRadius.circular(AppRadius.xl),
              border: Border.all(color: colors.divider, width: 1),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.xl),
              child: Column(
                children: [
                  for (int i = 0; i < kPortfolioItems.length; i++) ...[
                    if (i > 0) Container(height: 1, color: colors.divider),
                    PortfolioItemRow(
                      asset: assetFor(kPortfolioItems[i].assetId),
                      quote: quoteFor(kPortfolioItems[i].assetId),
                      item: kPortfolioItems[i],
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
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
        color: const Color(0xFF1A1E25), // TODO: token'a taşınacak
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Icon(icon, size: 20, color: colors.textSecondary),
    );
  }
}
