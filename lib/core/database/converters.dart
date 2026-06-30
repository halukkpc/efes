import 'package:drift/drift.dart';

import '../../shared/mock/asset_category.dart';
import '../../shared/mock/price_direction.dart';

class AssetCategoryConverter extends TypeConverter<AssetCategory, String> {
  const AssetCategoryConverter();

  @override
  AssetCategory fromSql(String fromDb) => AssetCategory.values.firstWhere(
    (e) => e.name == fromDb,
    orElse: () => AssetCategory.gold,
  );

  @override
  String toSql(AssetCategory value) => value.name;
}

class PriceDirectionConverter extends TypeConverter<PriceDirection, String> {
  const PriceDirectionConverter();

  @override
  PriceDirection fromSql(String fromDb) => PriceDirection.values.firstWhere(
    (e) => e.name == fromDb,
    orElse: () => PriceDirection.flat,
  );

  @override
  String toSql(PriceDirection value) => value.name;
}
