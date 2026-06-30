import 'package:drift/drift.dart';

import 'assets_table.dart';

class PortfolioItems extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get assetId => text().references(Assets, #id)();
  RealColumn get amount => real()();
  RealColumn get avgCostTry => real()();
  DateTimeColumn get addedAt => dateTime()();
}
