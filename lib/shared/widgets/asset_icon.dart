import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../mock/asset_category.dart';

/// Varlık kategorisi ikonu — fiyat satırının solundaki renkli nokta.
/// Altın marka sarısı, gümüş (metal) nötr gri.
///
/// Döviz/parite için para birimi sembolü çizen bir yol daha vardı; o
/// kategoriler v16'da kaldırıldığı için erişilemez hale geldi ve silindi
/// (bkz. [AssetCategory]).
class AssetIcon extends StatelessWidget {
  final AssetCategory category;
  final double size;

  const AssetIcon({super.key, required this.category, required this.size});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final dotColor = category == AssetCategory.gold
        ? colors.accent
        : colors.neutral;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
    );
  }
}
