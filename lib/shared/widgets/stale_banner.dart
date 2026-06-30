import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/constants/app_icons.dart';
import '../../core/constants/app_strings.dart';
import '../../core/theme/app_theme.dart';

/// "Fiyatlar güncel değil" turuncu banner.
/// Fiyat verisi [2 dk]'dan eskiyse PricesPage AppBar altında gösterilir.
class StaleBanner extends StatelessWidget {
  final DateTime lastUpdate;
  final VoidCallback onRefresh;

  const StaleBanner({
    super.key,
    required this.lastUpdate,
    required this.onRefresh,
  });

  // Locale belirtmiyoruz — HH:mm pattern'de locale etkisi yok,
  // locale init overhead'inden kaçınmak için kasıtlı.
  static final _timeFmt = DateFormat('HH:mm');

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final timeStr = _timeFmt.format(lastUpdate);

    return Container(
      decoration: BoxDecoration(
        color: colors.stale.withValues(alpha: 0.14),
        border: Border(
          bottom: BorderSide(
            color: colors.stale.withValues(alpha: 0.25),
            width: 1,
          ),
        ),
      ),
      padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 15),
      child: Row(
        children: [
          Icon(AppIcons.staleWarning, color: colors.stale, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  AppStrings.staleBannerTitle,
                  style: AppTypography.caption(
                    colors.stale,
                  ).copyWith(fontWeight: FontWeight.w600),
                ),
                Text(
                  '${AppStrings.staleBannerLastPrefix} $timeStr'
                  ' · ${AppStrings.staleBannerConnecting}',
                  style: AppTypography.caption(colors.textSecondary),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          GestureDetector(
            onTap: onRefresh,
            child: Text(
              AppStrings.staleBannerRefresh,
              style: AppTypography.caption(
                colors.stale,
              ).copyWith(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
