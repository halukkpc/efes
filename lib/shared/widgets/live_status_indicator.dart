import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/constants/app_strings.dart';
import '../../core/theme/app_theme.dart';

/// AppBar altındaki "canlı" durum göstergesi.
/// 6×6 yeşil nokta + 12×12 halo çemberi + "Son güncelleme HH:mm" metni.
class LiveStatusIndicator extends StatelessWidget {
  final DateTime lastUpdate;

  const LiveStatusIndicator({super.key, required this.lastUpdate});

  static final _timeFmt = DateFormat('HH:mm');

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final timeStr = _timeFmt.format(lastUpdate);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Dış 12×12 halo (up rengi %18 opaklık) + iç 6×6 dolu nokta
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: colors.up.withValues(alpha: 0.18),
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: colors.up,
                shape: BoxShape.circle,
              ),
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.s2),
        Text(
          '${AppStrings.liveStatusPrefix} $timeStr',
          style: AppTypography.caption(colors.textSecondary),
        ),
      ],
    );
  }
}
