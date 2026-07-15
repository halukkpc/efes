import 'package:flutter/material.dart';

import '../../core/constants/app_icons.dart';
import '../../core/constants/app_strings.dart';
import '../../core/theme/app_theme.dart';

/// Fiyatların üstünde gösterilen bağlantı/kaynak uyarı şeridi.
///
/// [StaleBanner]'dan daha güçlü bir uyarıdır: fiyatlar gizlenmez ama kullanıcı
/// gördüğü değerin canlı OLMADIĞINI net anlar. İki varyantı vardır (bkz. named
/// constructor'lar):
///   - [ConnectionBanner.offline]  — internet yok (kırmızı, ciddi).
///   - [ConnectionBanner.source]   — internet var ama fiyat kaynağı erişilemez
///     (turuncu, geçici; kullanıcı kendi bağlantısını suçlamasın).
///
/// [onRetry] "Yenile"ye basınca çağrılır — mevcut fiyatı bozmadan yeni bir
/// tazeleme dener.
class ConnectionBanner extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  /// Şeridin ana rengi — tema extension'ından çözülür ([_Tone]).
  final _Tone _tone;
  final VoidCallback onRetry;

  const ConnectionBanner._({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this._tone,
    required this.onRetry,
  });

  /// İnternet yok — ciddi (kırmızı) ton.
  ///
  /// [lastUpdate] verilirse alt satırda gösterilen fiyatın yaşı yazılır
  /// ("Son fiyat: 9 Tem 14:32") — kullanıcı kaç günlük/saatlik veriye baktığını
  /// görsün ("yanlış fiyat gösterme" prensibi). Yoksa genel uyarıya düşülür.
  factory ConnectionBanner.offline({
    Key? key,
    required VoidCallback onRetry,
    DateTime? lastUpdate,
  }) => ConnectionBanner._(
    key: key,
    icon: AppIcons.noConnection,
    title: AppStrings.offlineBannerTitle,
    subtitle: lastUpdate != null
        ? '${AppStrings.offlineBannerLastPrefix}: ${_formatLastUpdate(lastUpdate)}'
        : AppStrings.offlineBannerSubtitle,
    tone: _Tone.down,
    onRetry: onRetry,
  );

  /// Fiyat kaynağı erişilemez (bağlantı var) — geçici (turuncu) ton.
  factory ConnectionBanner.source({Key? key, required VoidCallback onRetry}) =>
      ConnectionBanner._(
        key: key,
        icon: AppIcons.sourceUnavailable,
        title: AppStrings.sourceBannerTitle,
        subtitle: AppStrings.sourceBannerSubtitle,
        tone: _Tone.stale,
        onRetry: onRetry,
      );

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final accent = switch (_tone) {
      _Tone.down => colors.down,
      _Tone.stale => colors.stale,
    };

    return Container(
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.14),
        border: Border(
          bottom: BorderSide(color: accent.withValues(alpha: 0.28), width: 1),
        ),
      ),
      padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 15),
      child: Row(
        children: [
          Icon(icon, color: accent, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: AppTypography.caption(
                    accent,
                  ).copyWith(fontWeight: FontWeight.w600),
                ),
                Text(
                  subtitle,
                  style: AppTypography.caption(colors.textSecondary),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          GestureDetector(
            onTap: onRetry,
            child: Text(
              AppStrings.staleBannerRefresh,
              style: AppTypography.caption(
                accent,
              ).copyWith(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

/// "9 Tem 14:32" — Türkçe kısa ay + 24s saat. intl locale init gerektirmesin
/// diye ay adları elde tutulur; yerel saate çevrilir.
String _formatLastUpdate(DateTime dt) {
  const months = [
    'Oca',
    'Şub',
    'Mar',
    'Nis',
    'May',
    'Haz',
    'Tem',
    'Ağu',
    'Eyl',
    'Eki',
    'Kas',
    'Ara',
  ];
  final local = dt.toLocal();
  String two(int n) => n.toString().padLeft(2, '0');
  return '${local.day} ${months[local.month - 1]} '
      '${two(local.hour)}:${two(local.minute)}';
}

/// Şerit tonu — hangi semantik rengin kullanılacağını seçer.
enum _Tone { down, stale }
