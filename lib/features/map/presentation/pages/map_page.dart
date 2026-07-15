import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/constants/app_icons.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/constants/shop_info.dart';
import '../../../../core/theme/app_theme.dart';

/// Uygulama içi tam ekran harita sekmesi. Alt navigasyonun 3. sekmesi
/// (bkz. RootShell._pages). Mağaza konumunda altın bir pin gösterir; altta
/// ad + adres + "Haritada Aç" kartı — buton sistem harita uygulamasında yol
/// tarifi için [ShopInfo.mapsUri]'yi harici açar.
///
/// Tile'lar OpenStreetMap'ten gelir (API anahtarı gerektirmez); kullanım
/// politikası gereği "© OpenStreetMap" atıfı sağ üstte gösterilir — alt bilgi
/// kartıyla çakışmasın diye üste alındı.
class MapPage extends StatelessWidget {
  const MapPage({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final shopLatLng = const LatLng(ShopInfo.latitude, ShopInfo.longitude);

    return Scaffold(
      body: Stack(
        children: [
          FlutterMap(
            options: MapOptions(
              initialCenter: shopLatLng,
              initialZoom: 16,
              minZoom: 3,
              maxZoom: 19,
              interactionOptions: const InteractionOptions(
                flags:
                    InteractiveFlag.pinchZoom |
                    InteractiveFlag.drag |
                    InteractiveFlag.doubleTapZoom,
              ),
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.logiko.efes',
                maxNativeZoom: 19,
              ),
              MarkerLayer(
                markers: [
                  Marker(
                    point: shopLatLng,
                    width: 44,
                    height: 44,
                    alignment: Alignment.topCenter,
                    // Gölgesiz — blur'lu Shadow, harita pan'i sırasında ayrı bir
                    // snapshot'a rasterize olup transform'u kaçırıyor ve eski
                    // konumunda donuyordu.
                    child: Icon(
                      AppIcons.mapPin,
                      size: 40,
                      color: colors.accent,
                    ),
                  ),
                ],
              ),
              // Atıf sağ ÜSTTE — alt bilgi kartıyla çakışmasın.
              RichAttributionWidget(
                alignment: AttributionAlignment.bottomRight,
                showFlutterMapAttribution: false,
                attributions: [
                  TextSourceAttribution(
                    '© OpenStreetMap',
                    onTap: () => launchUrl(
                      Uri.parse('https://openstreetmap.org/copyright'),
                      mode: LaunchMode.externalApplication,
                    ),
                  ),
                ],
              ),
            ],
          ),
          // Alt overlay — mağaza adı + adres + "Haritada Aç" (harici Maps).
          Positioned(
            left: AppSpacing.s4,
            right: AppSpacing.s4,
            bottom: AppSpacing.s4,
            child: _ShopInfoOverlay(onOpenMaps: () => _openMaps(context)),
          ),
        ],
      ),
    );
  }

  Future<void> _openMaps(BuildContext context) async {
    try {
      final ok = await launchUrl(
        ShopInfo.mapsUri,
        mode: LaunchMode.externalApplication,
      );
      if (!ok && context.mounted) _showError(context);
    } catch (_) {
      if (context.mounted) _showError(context);
    }
  }

  void _showError(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text(AppStrings.contactLaunchError)),
    );
  }
}

/// Harita sayfasının alt overlay kartı — mağaza adı + adres + "Haritada Aç".
/// Tıklanır (kartın tamamı), sistem harita uygulamasında yol tarifi açar.
class _ShopInfoOverlay extends StatelessWidget {
  final VoidCallback onOpenMaps;

  const _ShopInfoOverlay({required this.onOpenMaps});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final scheme = Theme.of(context).colorScheme;

    return Material(
      color: scheme.surface,
      elevation: 4,
      borderRadius: BorderRadius.circular(AppRadius.xl),
      child: InkWell(
        onTap: onOpenMaps,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.xl),
            border: Border.all(color: colors.divider, width: 1),
          ),
          padding: const EdgeInsets.all(AppSpacing.s4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                ShopInfo.name,
                style: AppTypography.sectionTitle(scheme.onSurface),
              ),
              const SizedBox(height: 4),
              Text(
                ShopInfo.address,
                style: AppTypography.body(colors.textSecondary),
              ),
              const SizedBox(height: AppSpacing.s3),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Icon(AppIcons.directions, size: 16, color: colors.accent),
                  const SizedBox(width: 6),
                  Text(
                    AppStrings.contactDirections,
                    style: AppTypography.body(
                      colors.accent,
                    ).copyWith(fontWeight: FontWeight.w600),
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
