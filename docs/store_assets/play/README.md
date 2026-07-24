# Google Play görselleri

Play Console'a yüklenecek görseller. Bunlar **orijinal pazarlama tasarımları** —
çevrilmemiş, olduğu gibi kullanılır.

## Varlıklar

| Dosya | Boyut | Kullanım |
|---|---|---|
| `efes_feature_graphic.png` | 1024×500 | Feature graphic (**zorunlu**, Play'e özel) |
| `efes_magaza_gorseli_01.png` | 1080×1920 | Kapak (logo + tagline) |
| `efes_magaza_gorseli_02.png` | 1080×1920 | Fiyat listesi ana ekranı |
| `efes_magaza_gorseli_03.png` | 1080×1920 | "Bir Dokunuş Uzağınızda" |
| `efes_magaza_gorseli_04.png` | 1080×1920 | "Adana'nın Kuyumcusu" |
| `efes_magaza_gorseli_05.png` | 1080×1920 | Harita / konum |
| `efes_magaza_gorseli_06.png` | 1080×1920 | "Anlık Güncel" (canlı veri) |

## Boyut uygunluğu

- Telefon ekran görüntüleri: 1080×1920 = 9:16, Play'in kabul aralığında (kenar
  320–3840px) → birebir uygun.
- Feature graphic: tam 1024×500 → Play'in istediği boyut.

## App Store ile ilişki

App Store'da **feature graphic yoktur**. App Store ekran görüntüleri bu görsellerin
1290×2796'ya çevrilmiş halidir → `../appstore/` (yöntem orada README'de).

Metadata metinleri: `../../store_metadata.md`
