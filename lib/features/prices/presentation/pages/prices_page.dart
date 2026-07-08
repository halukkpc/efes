import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_icons.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/database/database.dart';
import '../../../../core/di/service_locator.dart';
import '../../../../core/settings/settings_controller.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/no_connection_view.dart';
import '../../../../shared/mock/asset_category.dart';
import '../../../../shared/widgets/connection_banner.dart';
import '../../../../shared/widgets/live_status_indicator.dart';
import '../../../../shared/widgets/stale_banner.dart';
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

class PricesView extends StatelessWidget {
  const PricesView({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(96),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.s4,
              vertical: AppSpacing.s4,
            ),
            child: Row(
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
                    const SizedBox(height: 2),
                    Text(
                      AppStrings.pricesInfoNote,
                      style: AppTypography.caption(colors.textSecondary),
                    ),
                  ],
                ),
                const Spacer(),
                GestureDetector(
                  onTap: () {
                    // Açık ↔ koyu tema arasında geçiş yapar (Sistem seçilmiş
                    // olsa bile artık belirgin bir seçim uygulanır).
                    final isDark =
                        Theme.of(context).brightness == Brightness.dark;
                    sl<SettingsController>().themeMode = isDark
                        ? ThemeMode.light
                        : ThemeMode.dark;
                  },
                  child: _AppBarIconButton(
                    icon: Theme.of(context).brightness == Brightness.dark
                        ? AppIcons.lightMode
                        : AppIcons.darkMode,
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
            ConnectionFailure() => NoConnectionView(
              onRetry: () => context.read<PricesBloc>().add(
                const PricesRefreshRequested(),
              ),
            ),
            PricesError(:final message) => _ErrorBody(message: message),
            // Boş liste (ilk açılış, DB henüz dolmadı) = yükleniyor kabul.
            PricesLoaded(:final prices) when prices.isEmpty =>
              const _LoadingBody(),
            PricesLoaded(
              :final prices,
              :final assets,
              :final isRefreshing,
              :final connection,
            ) =>
              _LoadedBody(
                prices: prices,
                assets: assets,
                isRefreshing: isRefreshing,
                connection: connection,
              ),
          };
        },
      ),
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

/// Dolu durum — offline/stale banner + refresh göstergesi + kartlar.
class _LoadedBody extends StatelessWidget {
  final List<PriceWithStatus> prices;
  final List<Asset> assets;
  final bool isRefreshing;
  final PricesConnection connection;

  const _LoadedBody({
    required this.prices,
    required this.assets,
    required this.isRefreshing,
    required this.connection,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final scheme = Theme.of(context).colorScheme;

    final priceById = {for (final p in prices) p.assetId: p};
    // Tüm liste aynı çağrıda güncellendiği için tek kontrol yeterli.
    final isStale = prices.any((p) => p.isStale);
    final lastUpdate = prices.first.quote.updatedAt;

    void retry() =>
        context.read<PricesBloc>().add(const PricesRefreshRequested());

    // Altın + gümüş (metal) tek "BİRİM" kartında birleşik — ayrı kart yok.
    // `assets` zaten sortOrder'a göre sıralı geldiğinden filtre sırayı bozmaz.
    final unitAssets = assets
        .where(
          (a) =>
              a.category == AssetCategory.gold ||
              a.category == AssetCategory.metal,
        )
        .toList();
    final currencyAssets = assets
        .where((a) => a.category == AssetCategory.currency)
        .toList();

    // Öncelik: internet yok > kaynak erişilemez > veri eskidi > sorun yok.
    final bool hasConnectionProblem = connection != PricesConnection.ok;
    final Widget banner = switch (connection) {
      PricesConnection.offline => ConnectionBanner.offline(
        key: const ValueKey('offline-banner'),
        onRetry: retry,
      ),
      PricesConnection.sourceUnavailable => ConnectionBanner.source(
        key: const ValueKey('source-banner'),
        onRetry: retry,
      ),
      PricesConnection.ok when isStale => StaleBanner(
        key: const ValueKey('stale-banner'),
        lastUpdate: lastUpdate,
        onRefresh: retry,
      ),
      PricesConnection.ok => const SizedBox(
        key: ValueKey('no-banner'),
        width: double.infinity,
      ),
    };

    return Column(
      children: [
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          child: banner,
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
          // Bağlantı/kaynak sorununda fiyatları soluklaştır — "bu değerler canlı
          // değil" hissini güçlendirir; fiyatlar yine görünür ve kaydırılabilir.
          child: AnimatedOpacity(
            duration: const Duration(milliseconds: 200),
            opacity: hasConnectionProblem ? 0.5 : 1,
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
                children: [
                  _PriceCard(
                    header: AppStrings.sectionUnit,
                    assets: unitAssets,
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
        ),
      ],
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
          header: AppStrings.sectionUnit,
          rowCount: 7,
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
          key: ValueKey(asset.id),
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
        color: colors.controlSurface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: colors.divider, width: 1),
      ),
      child: Icon(icon, size: 20, color: colors.textSecondary),
    );
  }
}
