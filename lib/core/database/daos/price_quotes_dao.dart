part of '../database.dart';

@DriftAccessor(tables: [PriceQuotes])
class PriceQuotesDao extends DatabaseAccessor<AppDatabase>
    with _$PriceQuotesDaoMixin {
  PriceQuotesDao(super.db);

  Future<void> upsertQuote(PriceQuotesCompanion quote) =>
      into(priceQuotes).insertOnConflictUpdate(quote);

  Future<void> upsertAll(List<PriceQuotesCompanion> quotes) => batch((b) {
    b.insertAll(priceQuotes, quotes, mode: InsertMode.insertOrReplace);
  });

  Stream<List<PriceQuote>> watchAll() => select(priceQuotes).watch();

  Stream<PriceQuote?> watchByAssetId(String assetId) =>
      (select(priceQuotes)..where((q) => q.assetId.equals(assetId)))
          .watchSingleOrNull();
}
