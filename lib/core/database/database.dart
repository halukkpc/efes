import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/sqlite3.dart';

import '../../shared/mock/asset_category.dart';
import '../../shared/mock/price_direction.dart';
import 'converters.dart';
import 'tables/assets_table.dart';
import 'tables/price_quotes_table.dart';

part 'database.g.dart';
part 'daos/assets_dao.dart';
part 'daos/price_quotes_dao.dart';

@DriftDatabase(tables: [Assets, PriceQuotes], daos: [AssetsDao, PriceQuotesDao])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  @override
  int get schemaVersion => 17;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (m, from, to) async {
      // v2: Assets.isFavorite eklendi.
      if (from < 2) {
        await m.addColumn(assets, assets.isFavorite);
      }
      // v3: ONS altını (fiyatı gram'dan türetilir) — mevcut kurulumlara ekle.
      if (from < 3) {
        await into(assets).insert(kOnsAsset, mode: InsertMode.insertOrIgnore);
      }
      // v4: Altın türevleri (Has, Cumhuriyet, ziynet, ayarlı) — mevcutlara ekle.
      if (from < 4) {
        await batch((b) {
          b.insertAll(assets, kGoldCoinAssets, mode: InsertMode.insertOrIgnore);
        });
      }
      // v5: Gümüş (metal kategorisi) — mevcut kurulumlara ekle.
      if (from < 5) {
        await into(
          assets,
        ).insert(kSilverAsset, mode: InsertMode.insertOrIgnore);
      }
      // v6: 22 ayar (has'tan türetilir) ekle + mevcut 'Has' → '24 Ayar' adı.
      if (from < 6) {
        await into(
          assets,
        ).insert(kAyar22Asset, mode: InsertMode.insertOrIgnore);
        await (update(assets)..where((a) => a.id.equals('has_altin'))).write(
          const AssetsCompanion(
            name: Value('24 Ayar Has Altın'),
            shortName: Value('24 Ayar'),
          ),
        );
      }
      // v7: Altın kartı yeniden sıralandı — ayarlılar (14/18/22/24) Gram'ın
      // hemen altında; sarraf/ziynet ortada; Ons en sonda. Mevcut kurulumlara
      // yeni sortOrder yazılır (yeni kurulumlar seed'den zaten alır).
      if (from < 7) {
        await batch((b) {
          kGoldSortOrderV7.forEach((id, order) {
            b.update(
              assets,
              AssetsCompanion(sortOrder: Value(order)),
              where: (a) => a.id.equals(id),
            );
          });
        });
      }
      // v8: Bazı altın kalemleri kaldırıldı (14/18 Ayar, Bilezik, Gremse, Hamit,
      // Reşat, Cumhuriyet). Önce fiyat kayıtları, sonra varlık satırları silinir.
      if (from < 8) {
        await (delete(
          priceQuotes,
        )..where((q) => q.assetId.isIn(kRemovedGoldAssetIdsV8))).go();
        await (delete(
          assets,
        )..where((a) => a.id.isIn(kRemovedGoldAssetIdsV8))).go();
      }
      // v9: fiyat kaynağı altinapi'ye geçti — İkibuçuk/Beşli'nin yeni kaynakta
      // karşılığı yok, mevcut kurulumlardan silinir.
      if (from < 9) {
        await (delete(
          priceQuotes,
        )..where((q) => q.assetId.isIn(kRemovedGoldAssetIdsV9))).go();
        await (delete(
          assets,
        )..where((a) => a.id.isIn(kRemovedGoldAssetIdsV9))).go();
      }
      // v10: Truncgil'e tamamen veda edildi (sadece altinapi) — işçilikli
      // Gram Altın'ın altinapi'de karşılığı yok, mevcut kurulumlardan silinir.
      if (from < 10) {
        await (delete(
          priceQuotes,
        )..where((q) => q.assetId.isIn(kRemovedGoldAssetIdsV10))).go();
        await (delete(
          assets,
        )..where((a) => a.id.isIn(kRemovedGoldAssetIdsV10))).go();
      }
      // v11: Portföy özelliği kaldırıldı — tablo tamamen siliniyor.
      if (from < 11) {
        await m.deleteTable('portfolio_items');
      }
      // v12: Birim kartı yeniden düzenlendi — Ata ve Ons kaldırıldı; 1GR24K
      // (Gautry ile aynı HAS verisini okuyan ikinci satır) eklendi; tüm
      // birim/döviz etiketleri büyük harfe çevrildi. Çalışma zamanında
      // `toUpperCase()` KULLANILMIYOR — Türkçe i/İ ayrımını bilmediği için
      // yanlış sonuç verir (örn. "Sterlin" → "STERLIN" olurdu, doğrusu
      // "STERLİN"); bu yüzden veride doğrudan büyük harf yazılıyor.
      if (from < 12) {
        await (delete(
          priceQuotes,
        )..where((q) => q.assetId.isIn(kRemovedGoldAssetIdsV12))).go();
        await (delete(
          assets,
        )..where((a) => a.id.isIn(kRemovedGoldAssetIdsV12))).go();
        await into(
          assets,
        ).insert(kAyar24Asset, mode: InsertMode.insertOrIgnore);
        await (update(assets)..where((a) => a.id.equals('has_altin'))).write(
          const AssetsCompanion(shortName: Value('GAUTRY')),
        );
        await (update(assets)..where((a) => a.id.equals('ceyrek'))).write(
          const AssetsCompanion(shortName: Value('ÇEYREK')),
        );
        await (update(assets)..where((a) => a.id.equals('yarim'))).write(
          const AssetsCompanion(shortName: Value('YARIM')),
        );
        await (update(assets)..where((a) => a.id.equals('tam'))).write(
          const AssetsCompanion(shortName: Value('TÜM')),
        );
        await (update(assets)..where((a) => a.id.equals('ayar_22'))).write(
          const AssetsCompanion(shortName: Value('1GR22K')),
        );
        await (update(assets)..where((a) => a.id.equals('gumus'))).write(
          const AssetsCompanion(shortName: Value('GÜMÜŞ')),
        );
        await (update(assets)..where((a) => a.id.equals('usd_try'))).write(
          const AssetsCompanion(name: Value('DOLAR')),
        );
        await (update(assets)..where((a) => a.id.equals('eur_try'))).write(
          const AssetsCompanion(name: Value('EURO')),
        );
        await (update(assets)..where((a) => a.id.equals('gbp_try'))).write(
          const AssetsCompanion(name: Value('STERLİN')),
        );
        await batch((b) {
          kUnitSortOrderV12.forEach((id, order) {
            b.update(
              assets,
              AssetsCompanion(sortOrder: Value(order)),
              where: (a) => a.id.equals(id),
            );
          });
        });
      }
      // v13: v12'yi zaten çalıştırmış cihazlarda etiketler hâlâ küçük harfti
      // (bu düzeltme v12'nin kendisine eklendiğinde, o kod o cihazlarda bir
      // daha ÇALIŞMAZ — schemaVersion zaten 12'ye yükselmiş olur). Aynı
      // büyük harf yazma işlemi burada TEKRAR uygulanır ki her cihaza ulaşsın.
      if (from < 13) {
        await (update(assets)..where((a) => a.id.equals('has_altin'))).write(
          const AssetsCompanion(shortName: Value('GAUTRY')),
        );
        await (update(assets)..where((a) => a.id.equals('ceyrek'))).write(
          const AssetsCompanion(shortName: Value('ÇEYREK')),
        );
        await (update(assets)..where((a) => a.id.equals('yarim'))).write(
          const AssetsCompanion(shortName: Value('YARIM')),
        );
        await (update(assets)..where((a) => a.id.equals('tam'))).write(
          const AssetsCompanion(shortName: Value('TÜM')),
        );
        await (update(assets)..where((a) => a.id.equals('ayar_22'))).write(
          const AssetsCompanion(shortName: Value('1GR22K')),
        );
        await (update(assets)..where((a) => a.id.equals('ayar_24'))).write(
          const AssetsCompanion(shortName: Value('1GR24K')),
        );
        await (update(assets)..where((a) => a.id.equals('gumus'))).write(
          const AssetsCompanion(shortName: Value('GÜMÜŞ')),
        );
        await (update(assets)..where((a) => a.id.equals('usd_try'))).write(
          const AssetsCompanion(name: Value('DOLAR')),
        );
        await (update(assets)..where((a) => a.id.equals('eur_try'))).write(
          const AssetsCompanion(name: Value('EURO')),
        );
        await (update(assets)..where((a) => a.id.equals('gbp_try'))).write(
          const AssetsCompanion(name: Value('STERLİN')),
        );
      }
      // v14: (bu sürümde denendi, v15'te terk edildi) — günlük % değişimi
      // cihazda takip etmek için 3 kolon eklenmişti. Ham SQL kullanılıyor
      // çünkü kolonlar artık PriceQuotes tablosunda tanımlı değil (v15'te
      // kaldırıldı) — Dart getter'ları üzerinden referans verilemez.
      if (from < 14) {
        await m.database.customStatement(
          'ALTER TABLE price_quotes ADD COLUMN open_buy REAL',
        );
        await m.database.customStatement(
          'ALTER TABLE price_quotes ADD COLUMN open_sell REAL',
        );
        await m.database.customStatement(
          'ALTER TABLE price_quotes ADD COLUMN open_date INTEGER',
        );
      }
      // v15: Günlük % değişim referansı cihazdan (v14) worker'a taşındı —
      // artık efes-price-proxy her gece yarısı gerçek açılışı kaydedip
      // yanıta ekliyor (bkz. altinapi_client.dart, price_repository.dart).
      // v14'ün kolonları artık kullanılmıyor, kaldırılır.
      if (from < 15) {
        for (final col in ['open_buy', 'open_sell', 'open_date']) {
          try {
            await m.database.customStatement(
              'ALTER TABLE price_quotes DROP COLUMN $col',
            );
          } catch (_) {
            // v14'ü hiç görmemiş cihazda kolon zaten yok — yok say.
          }
        }
      }
      // v16: Gümüş (gumus), Dolar (usd_try), Euro (eur_try), Sterlin (gbp_try)
      // kaldırıldı — artık uygulamada sadece 6 altın birimi var. Mevcut kurulumlara
      // bu assetId'lerin fiyat kayıtları ve asset satırları silinir.
      if (from < 16) {
        await (delete(
          priceQuotes,
        )..where((q) => q.assetId.isIn(kRemovedAssetsV16))).go();
        await (delete(assets)..where((a) => a.id.isIn(kRemovedAssetsV16))).go();
      }
      // v17: has_altin'in kısa adı GAUTRY → HAS olarak güncellenir. v12/v13'te
      // GAUTRY yazılmıştı; o migration'lar o cihazlarda bir daha çalışmaz.
      // Ayrı bir sürüm numarası ile her cihaza (v16'ya zaten çıkmış olsa bile)
      // ulaşması garanti edilir.
      if (from < 17) {
        await (update(assets)..where((a) => a.id.equals('has_altin'))).write(
          const AssetsCompanion(shortName: Value('HAS')),
        );
      }
    },
  );

  /// Fiziksel SQLite bağlantısı — arka plan izolate'ında çalışır.
  /// get_it kaydı: getIt.registerSingleton(AppDatabase(AppDatabase.openConnection()))
  static LazyDatabase openConnection() {
    return LazyDatabase(() async {
      final dir = await getApplicationDocumentsDirectory();
      final file = File(p.join(dir.path, 'efes.sqlite'));
      // Bozuk dosya varsa aç(a)madan önce sil — aksi halde uygulama kalıcı
      // olarak fiyat yükleyemez (brick). Kaybolan tek şey favoriler.
      recoverIfCorrupt(file);
      return NativeDatabase.createInBackground(file);
    });
  }

  /// Bozuk bir SQLite dosyasını tespit edip siler ki bir sonraki açılışta
  /// sıfırdan (sağlam) oluşturulsun. `PRAGMA quick_check` ile hızlı bir bütünlük
  /// taraması yapar.
  ///
  /// **Yalnızca KESİN bozulma sinyalinde siler:** [SqliteException] (dosya SQLite
  /// değil / okunamıyor) ya da quick_check `ok` dönmezse. Kütüphane yüklenememesi
  /// gibi BELİRSİZ hatalarda dosyaya DOKUNMAZ — sağlam bir DB'yi yanlışlıkla yok
  /// etmemek için (bu durumda normal açılış akışı devam eder).
  ///
  /// Kaybolan tek veri favorilerdir (fiyat cache'i ve varlık listesi yeniden
  /// üretilebilir); açılmayan bir DB'ye kıyasla kabul edilebilir bir bedel.
  @visibleForTesting
  static void recoverIfCorrupt(File file) {
    if (!file.existsSync() || file.lengthSync() == 0) return;
    try {
      final db = sqlite3.open(file.path);
      try {
        final rows = db.select('PRAGMA quick_check(1);');
        final result = rows.isNotEmpty
            ? (rows.first.values.first as String?)?.toLowerCase()
            : null;
        if (result != 'ok') _deleteQuietly(file);
      } finally {
        db.close();
      }
    } on SqliteException catch (_) {
      // Dosya açılamıyor / "not a database" → bozuk, sil.
      _deleteQuietly(file);
    } catch (_) {
      // Belirsiz hata (ör. native kütüphane yüklenemedi) → dosyayı KORU.
    }
  }

  /// SQLite dosyasını ve WAL/SHM yan dosyalarını sessizce siler.
  static void _deleteQuietly(File file) {
    for (final path in [file.path, '${file.path}-wal', '${file.path}-shm']) {
      try {
        final f = File(path);
        if (f.existsSync()) f.deleteSync();
      } catch (_) {
        // Silinemezse yapacak bir şey yok; açılış yine de denenir.
      }
    }
  }
}
