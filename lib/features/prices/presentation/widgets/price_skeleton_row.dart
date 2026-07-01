import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';

/// PriceRow yüksekliğinde soluk yükleniyor placeholder'ı.
/// Shimmer paketi yok — sabit düşük opaklıkta nötr çubuklar.
class PriceSkeletonRow extends StatelessWidget {
  const PriceSkeletonRow({super.key});

  @override
  Widget build(BuildContext context) {
    final barColor = context.appColors.textSecondary.withValues(alpha: 0.14);

    return Padding(
      padding: const EdgeInsets.symmetric(
        vertical: 14,
        horizontal: AppSpacing.s4,
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: barColor,
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
          ),
          const SizedBox(width: AppSpacing.s3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _bar(barColor, width: 96, height: 13),
                const SizedBox(height: 6),
                _bar(barColor, width: 64, height: 11),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.s2),
          _bar(barColor, width: 72, height: 16),
        ],
      ),
    );
  }

  Widget _bar(Color color, {required double width, required double height}) =>
      Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(4),
        ),
      );
}
