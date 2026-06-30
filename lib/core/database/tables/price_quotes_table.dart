import 'package:drift/drift.dart';

import '../converters.dart';
import 'assets_table.dart';

class PriceQuotes extends Table {
  TextColumn get assetId => text().references(Assets, #id)();
  RealColumn get buy => real()();
  RealColumn get sell => real()();
  RealColumn get changePercent => real()();

  /// changeDirection, changePercent işaretinden türetilir (API doğrudan vermez).
  TextColumn get changeDirection =>
      text().map(const PriceDirectionConverter())();
  DateTimeColumn get updatedAt => dateTime()();
  TextColumn get source => text().withDefault(const Constant('truncgil'))();

  @override
  Set<Column> get primaryKey => {assetId};
}
