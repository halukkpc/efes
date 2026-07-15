# Efes — Claude Code Proje Spec'i

Bu dosya Claude Code'a ilk sprint için verilecek bağlamdır. Proje root'una `CLAUDE.md` olarak koy.

## Proje Kimliği

**İsim:** Efes
**Paket:** com.logiko.efes
**Stüdyo:** Logiko Studio
**Tagline:** Altın fiyat takip — sade, hızlı, reklamsız hisli.
**Kapsam:** Yalnızca altın (6 birim: HAS, 1GR22K, 1GR24K, Çeyrek, Yarım, Tam).
Döviz ve gümüş v16 migration'ında kaldırıldı (bkz. `kRemovedAssetsV16`).
**Hedef:** Türkiye, Türkçe, sıradan tüketici (yatırımcı değil). Google Play. Halka açık uygulama.

## Teknoloji Yığını

- Flutter (stable kanal, Binarix ile aynı sürüm)
- State: **flutter_bloc** (BLoC pattern, Binarix tutarlılığı)
- Lokal DB: **drift** (sqflite üzeri — Hive değil, bakım sorunları nedeniyle)
- HTTP: **dio** (interceptor + cache için)
- Bağımlılık enjeksiyon: **get_it**
- Tipografi: **google_fonts** (Plus Jakarta Sans + JetBrains Mono)
- Grafik: **fl_chart** (MVP), ileride Syncfusion community (mum grafik)
- Lokalizasyon: sadece tr_TR (intl paketi ile)

## Mimari Prensipler

- **Offline-first.** Veri önce DB'den okunur, sonra ağ. Stale-while-revalidate pattern.
- **Yanlış fiyat gösterme.** Veri eskidiyse (>2dk) UI'da `stale` damgası çıkar (turuncu rozet). Renk sessiz değil, gözle görülür.
- **Renk + işaret + ok.** Artış/düşüş asla yalnız renkle gösterilmez (renk körlüğü).
- **Tabular numbers.** Tüm fiyat alanları `fontFeatures: [FontFeature.tabularFigures()]` ile dikey hizalanır.
- **8pt grid.** Tüm spacing değerleri `AppSpacing` sabitlerinden gelir.

## Veri Modeli

```
Asset (varlık tanımı — statik)
  - id: String (örn. "gram_altin", "usd_try")
  - name: String ("Gram Altın")
  - shortName: String ("Gram")
  - category: AssetCategory (gold | currency | parity)
  - unit: String ("gram", "adet", "$")

PriceQuote (anlık fiyat)
  - assetId: String
  - buy: Decimal
  - sell: Decimal
  - changePercent: Decimal
  - changeDirection: PriceDirection (up | down | flat)
  - updatedAt: DateTime
  - source: String ("truncgil")

PortfolioItem (kullanıcının elindeki varlık)
  - id: int (autoincrement)
  - assetId: String
  - amount: Decimal (gram/adet/USD)
  - avgCostTry: Decimal (ortalama maliyet TL)
  - addedAt: DateTime
```

## İlk Sprint (Hafta 1) — SADECE UI

Bu sprintte **sadece görsel katman** üretilecek: tasarım sistemine bire bir uyan, statik mock data ile dolu, gezilebilir ekranlar. Veri katmanı, BLoC, API entegrasyonu, lokal DB, animasyon mantığı — bu sprintte **yok**. Detaylı sprint görevleri ayrı brifing dosyasında.

## Komut Konvansiyonları

- `flutter run` testleri Samsung Galaxy S23 (SM-S911B) üzerinde — Binarix ile aynı cihaz
- Lint: `flutter_lints` standart + ekstra: `prefer_const_constructors`, `avoid_print`
- Format: `dart format .` her commit öncesi
- Çalıştırmadan önce: `dart run build_runner build --delete-conflicting-outputs` (Drift code gen, sonraki sprintlerde)

## MCP & Token Kullanımı

- **Dart MCP + Context7** açık tutulacak (Flutter API doğrulama için)
- GitHub MCP sadece push/PR aşamasında açılır
- `/clear` her ana görev arasında — context şişmesin
- Bu CLAUDE.md kısa tutulacak; detay gerekirse ayrı doc dosyalarına bölünür

## Tasarım Referansı

`Efes_Tasarim_Sistemi.html` proje root'unda. Tüm renk/spacing/typography değerleri buradan birebir alındı, `lib/core/theme/app_theme.dart`'a aktarıldı. UI yaparken önce tasarım dosyasına bak, sonra kod.

## Kapsam Dışı Hatırlatma

Bu uygulama yatırım tavsiyesi vermez. UI'da hiçbir yerde "alın", "satın", "yatırım yapın" gibi ifade olmayacak. Sadece fiyat gösterimi.
