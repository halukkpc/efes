part of '../database.dart';

@DriftAccessor(tables: [PortfolioItems])
class PortfolioItemsDao extends DatabaseAccessor<AppDatabase>
    with _$PortfolioItemsDaoMixin {
  PortfolioItemsDao(super.db);

  Future<int> insertItem(PortfolioItemsCompanion item) =>
      into(portfolioItems).insert(item);

  Future<void> updateItem(PortfolioItemsCompanion item) =>
      (update(portfolioItems)..where((p) => p.id.equals(item.id.value)))
          .write(item);

  Future<void> deleteItem(int id) =>
      (delete(portfolioItems)..where((p) => p.id.equals(id))).go();

  Stream<List<PortfolioItem>> watchAll() => select(portfolioItems).watch();
}
