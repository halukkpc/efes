# Efes — Altın & Döviz Fiyat Takip

Logiko Studio · Türkiye pazarı · Google Play hedefi

> Sade, hızlı, reklamsız. Altın ve döviz fiyatlarını anlık takip, portföy hesaplama.

## Sprint 1 Durumu

**UI iskeleti tamamlandı — yalnızca mock data ile çalışıyor.**

- [x] Tema sistemi (token tabanlı, koyu/açık)
- [x] 3 sekme: Fiyatlar, Portföy, Çevirici
- [x] Fiyatlar: 2 bölüm (ALTIN / DÖVİZ), 8 satır, tabular rakamlar, ChangePill
- [x] Portföy: özet kart (gradient, RichText tutar, P&L), 3 kalem satırı, boş durum
- [x] Çevirici: statik gram↔TL dönüşümü, swap butonu
- [ ] Veri katmanı (API, drift DB, BLoC) — Sprint 2

## Çalıştırma

```bash
flutter pub get
flutter run
```

Flutter 3.44+ ve Dart 3.12+ gerektirir.

## Klasör Yapısı

```
lib/
  core/
    constants/   # AppStrings, AppIcons
    theme/       # AppTheme, AppColors, AppSpacing, AppRadius, AppTypography
    utils/       # number_format.dart (tr_TR formatları)
  features/
    prices/      # PricesPage, PriceRow, PriceSectionHeader
    portfolio/   # PortfolioPage, SummaryCard, ItemRow, EmptyView
    converter/   # ConverterPage, ConverterField, SwapButton
  shared/
    mock/        # MockAsset, MockPriceQuote, MockPortfolioItem + statik veriler
    widgets/     # AppBottomNav, ChangePill, AssetIcon, StaleBanner, LiveStatus
```

## Teknik Notlar

- **İkon seti:** Lucide (`lucide_icons_flutter`) — `phosphor_flutter` Flutter 3.44'te derlenmiyor
- **Hardcoded hex:** 5 değer token bekliyor (`// TODO: token` işaretli)
- **Sprint 2 için zemin:** BLoC, drift, dio entegrasyonu için mimari hazır
