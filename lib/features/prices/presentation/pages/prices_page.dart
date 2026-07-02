import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_icons.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/database/database.dart';
import '../../../../core/di/service_locator.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/mock/asset_category.dart';
import '../../../../shared/widgets/live_status_indicator.dart';
import '../../../../shared/widgets/stale_banner.dart';
import '../../../settings/presentation/pages/settings_page.dart';
import '../../bloc/prices_bloc.dart';
import '../../data/models/price_with_status.dart';
import '../widgets/price_row.dart';
import '../widgets/price_section_header.dart';
import '../widgets/price_skeleton_row.dart';

class PricesPage extends StatelessWidget {
  const PricesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<PricesBloc>(
      create: (_) => sl<PricesBloc>()..add(const PricesSubscriptionRequested()),
      child: const PricesView(),
    );
  }
}

class PricesView extends StatefulWidget {
  const PricesView({super.key});

  @override
  State<PricesView> createState() => _PricesViewState();
}

class _PricesViewState extends State<PricesView> {
  bool _searching = false;
  String _query = '';
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openSearch() => setState(() => _searching = true);

  void _closeSearch() => setState(() {
    _searching = false;
    _query = '';
    _searchController.clear();
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(80),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.s4,
              vertical: AppSpacing.s4,
            ),
            child: _searching
                ? _SearchBar(
                    controller: _searchController,
                    onChanged: (q) => setState(() => _query = q),
                    onClose: _closeSearch,
                    colors: colors,
                    scheme: scheme,
                  )
                : Row(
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
                          const _StatusLine(),
                        ],
                      ),
                      const Spacer(),
                      GestureDetector(
                        onTap: _openSearch,
                        child: _AppBarIconButton(
                          icon: AppIcons.search,
                          colors: colors,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.s2),
                      GestureDetector(
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const SettingsPage(),
                          ),
                        ),
                        child: _AppBarIconButton(
                          icon: AppIcons.settings,
                          colors: colors,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
      body: BlocBuilder<PricesBloc, PricesState>(
        builder: (context, state) {
          return switch (state) {
            PricesInitial() || PricesLoading() => const _LoadingBody(),
            PricesError(:final message) => _ErrorBody(message: message),
            // Boş liste (ilk açılış, DB henüz dolmadı) = yükleniyor kabul.
            PricesLoaded(:final prices) when prices.isEmpty =>
              const _LoadingBody(),
            PricesLoaded(:final prices, :final assets, :final isRefreshing) =>
              _LoadedBody(
                prices: prices,
                assets: assets,
                isRefreshing: isRefreshing,
                query: _query,
              ),
          };
        },
      ),
    );
  }
}

/// AppBar'daki satır-içi arama çubuğu.
class _SearchBar extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onClose;
  final AppColors colors;
  final ColorScheme scheme;

  const _SearchBar({
    required this.controller,
    required this.onChanged,
    required this.onClose,
    required this.colors,
    required this.scheme,
  });

  @override
  Widget build(BuildContext context) {
    OutlineInputBorder border(Color c) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.md),
      borderSide: BorderSide(color: c),
    );

    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: controller,
            onChanged: onChanged,
            autofocus: true,
            style: AppTypography.body(scheme.onSurface),
            cursorColor: colors.accent,
            decoration: InputDecoration(
              hintText: AppStrings.searchHint,
              hintStyle: AppTypography.body(colors.textSecondary),
              prefixIcon: Icon(
                AppIcons.search,
                size: 20,
                color: colors.textSecondary,
              ),
              filled: true,
              fillColor: scheme.surface,
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
              enabledBorder: border(colors.divider),
              focusedBorder: border(colors.accent),
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.s2),
        GestureDetector(
          onTap: onClose,
          child: _AppBarIconButton(icon: AppIcons.close, colors: colors),
        ),
      ],
    );
  }
}

/// AppBar altındaki durum satırı — veri varsa "Son güncelleme HH:mm",
/// yoksa "Güncelleniyor…".
class _StatusLine extends StatelessWidget {
  const _StatusLine();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PricesBloc, PricesState>(
      builder: (context, state) {
        final lastUpdate = switch (state) {
          PricesLoaded(:final prices) when prices.isNotEmpty =>
            prices.first.quote.updatedAt,
          _ => null,
        };
        if (lastUpdate != null) {
          return LiveStatusIndicator(lastUpdate: lastUpdate);
        }
        return Text(
          AppStrings.liveStatusUpdating,
          style: AppTypography.caption(context.appColors.textSecondary),
        );
      },
    );
  }
}

/// Dolu durum — stale banner + refresh göstergesi + kartlar.
class _LoadedBody extends StatelessWidget {
  final List<PriceWithStatus> prices;
  final List<Asset> assets;
  final bool isRefreshing;
  final String query;

  const _LoadedBody({
    required this.prices,
    required this.assets,
    required this.isRefreshing,
    this.query = '',
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final scheme = Theme.of(context).colorScheme;

    final priceById = {for (final p in prices) p.assetId: p};
    // Tüm liste aynı çağrıda güncellendiği için tek kontrol yeterli.
    final isStale = prices.any((p) => p.isStale);
    final lastUpdate = prices.first.quote.updatedAt;

    // Arama filtresi — isim ya da kısa ada göre (boş sorgu = hepsi).
    final q = query.trim().toLowerCase();
    bool matches(Asset a) =>
        q.isEmpty ||
        a.name.toLowerCase().contains(q) ||
        a.shortName.toLowerCase().contains(q);

    final goldAssets = assets
        .where((a) => a.category == AssetCategory.gold && matches(a))
        .toList();
    final currencyAssets = assets
        .where((a) => a.category == AssetCategory.currency && matches(a))
        .toList();
    final noResults =
        q.isNotEmpty && goldAssets.isEmpty && currencyAssets.isEmpty;

    return Column(
      children: [
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          child: isStale
              ? StaleBanner(
                  key: const ValueKey('stale-banner'),
                  lastUpdate: lastUpdate,
                  onRefresh: () => context.read<PricesBloc>().add(
                    const PricesRefreshRequested(),
                  ),
                )
              : const SizedBox(
                  key: ValueKey('no-banner'),
                  width: double.infinity,
                ),
        ),
        // Pull-to-refresh sırasında ince şerit — layout zıplamasın diye sabit 2px slot.
        SizedBox(
          height: 2,
          child: isRefreshing
              ? LinearProgressIndicator(
                  minHeight: 2,
                  color: colors.accent,
                  backgroundColor: Colors.transparent,
                )
              : null,
        ),
        Expanded(
          child: RefreshIndicator(
            color: colors.accent,
            onRefresh: () async {
              final bloc = context.read<PricesBloc>();
              bloc.add(const PricesRefreshRequested());
              // Refresh bitene kadar bekle (isRefreshing yeniden false olana dek).
              await bloc.stream.firstWhere(
                (s) => s is! PricesLoaded || !s.isRefreshing,
              );
            },
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: noResults
                  ? [_NoResults(query: query)]
                  : [
                      _PriceCard(
                        header: AppStrings.sectionGold,
                        assets: goldAssets,
                        priceById: priceById,
                        dividerColor: colors.divider,
                        scheme: scheme,
                      ),
                      _PriceCard(
                        header: AppStrings.sectionCurrency,
                        assets: currencyAssets,
                        priceById: priceById,
                        dividerColor: colors.divider,
                        scheme: scheme,
                      ),
                    ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Arama sonucu boş — "Sonuç bulunamadı" + aranan metin.
class _NoResults extends StatelessWidget {
  final String query;

  const _NoResults({required this.query});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final scheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.s4,
        AppSpacing.s12,
        AppSpacing.s4,
        AppSpacing.s4,
      ),
      child: Column(
        children: [
          Icon(AppIcons.search, size: 40, color: colors.textSecondary),
          const SizedBox(height: AppSpacing.s3),
          Text(
            AppStrings.pricesNoResults,
            style: AppTypography.sectionTitle(scheme.onSurface),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.s1),
          Text(
            '"$query"',
            style: AppTypography.caption(colors.textSecondary),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

/// Kart başlığındaki Alış/Satış etiketleri — "ALTIN"/"DÖVİZ" satırının sağına,
/// alttaki fiyat sütunlarıyla aynı genişlikte iki hücre olarak yerleşir.
class _AlisSatisLabels extends StatelessWidget {
  const _AlisSatisLabels();

  @override
  Widget build(BuildContext context) {
    final labelStyle = AppTypography.caption(
      context.appColors.textSecondary,
    ).copyWith(fontSize: 14, fontWeight: FontWeight.w600);

    Widget cell(String text) => SizedBox(
      width: PriceRow.columnWidth,
      child: Text(text, textAlign: TextAlign.right, style: labelStyle),
    );

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        cell(AppStrings.buyLabel),
        const SizedBox(width: AppSpacing.s2),
        cell(AppStrings.sellLabel),
      ],
    );
  }
}

/// Yükleniyor durumu — soluk skeleton kartlar.
class _LoadingBody extends StatelessWidget {
  const _LoadingBody();

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final scheme = Theme.of(context).colorScheme;

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        _SkeletonCard(
          header: AppStrings.sectionGold,
          rowCount: 5,
          dividerColor: colors.divider,
          scheme: scheme,
        ),
        _SkeletonCard(
          header: AppStrings.sectionCurrency,
          rowCount: 3,
          dividerColor: colors.divider,
          scheme: scheme,
        ),
      ],
    );
  }
}

/// Hata durumu — DB'de gösterecek veri yok.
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
              onPressed: () => context.read<PricesBloc>().add(
                const PricesRefreshRequested(),
              ),
              child: const Text(AppStrings.pricesErrorRetry),
            ),
          ],
        ),
      ),
    );
  }
}

/// Varlık grubunu kapsayan kart (ALTIN / DÖVİZ) — sadece fiyatı olan satırlar.
class _PriceCard extends StatelessWidget {
  final String header;
  final List<Asset> assets;
  final Map<String, PriceWithStatus> priceById;
  final Color dividerColor;
  final ColorScheme scheme;

  const _PriceCard({
    required this.header,
    required this.assets,
    required this.priceById,
    required this.dividerColor,
    required this.scheme,
  });

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (final asset in assets) {
      final price = priceById[asset.id];
      if (price == null) continue; // fiyatı henüz gelmemiş varlığı atla
      if (rows.isNotEmpty) rows.add(Container(height: 1, color: dividerColor));
      rows.add(
        PriceRow(
          asset: asset,
          price: price,
          onLongPress: () =>
              context.read<PricesBloc>().add(PricesFavoriteToggled(asset.id)),
        ),
      );
    }
    if (rows.isEmpty) return const SizedBox.shrink();

    return _CardShell(
      dividerColor: dividerColor,
      scheme: scheme,
      children: [
        PriceSectionHeader(header, trailing: const _AlisSatisLabels()),
        ...rows,
      ],
    );
  }
}

/// Skeleton kart — [rowCount] soluk satır.
class _SkeletonCard extends StatelessWidget {
  final String header;
  final int rowCount;
  final Color dividerColor;
  final ColorScheme scheme;

  const _SkeletonCard({
    required this.header,
    required this.rowCount,
    required this.dividerColor,
    required this.scheme,
  });

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (int i = 0; i < rowCount; i++) {
      if (i > 0) rows.add(Container(height: 1, color: dividerColor));
      rows.add(const PriceSkeletonRow());
    }
    return _CardShell(
      dividerColor: dividerColor,
      scheme: scheme,
      children: [PriceSectionHeader(header), ...rows],
    );
  }
}

/// Ortak kart kabuğu (kenarlık + radius + clip).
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
          children: children,
        ),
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
