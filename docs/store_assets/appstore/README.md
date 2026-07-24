# App Store ekran görüntüleri (iPhone 6.9")

App Store Connect'e yüklenecek ekran görüntüleri. Tümü **1290×2796** (iPhone 6.9"
zorunlu boyutu), **RGB / alfasız** (Apple ekran görüntülerinde alfa istemez).

## Kaynak ve üretim

Kaynak: masaüstündeki pazarlama tasarımları `efes_storage/Mağaza Görselleri/`
(1080×1920, 9:16 — Google Play için birebir uygun). Bunlar ham ekran görüntüsü
değil, çerçeve + başlık yazısı içeren tasarımlardır.

App Store 6.9" (1290×2796 ≈ 0.46) Play'in 9:16'sından (0.56) daha uzun olduğu için
görseller genişliğe göre 1290'a ölçeklenip, kalan dikey boşluk üst/alt kenar
renginin tekrarıyla (koyu gradyan zemin) dolduruldu. Zemin kenarları koyu ve düz
olduğundan dikiş görünmüyor. Yeniden çekim yapılmadı; tasarımlar korundu.

## Önerilen yükleme sırası

En güçlü işlev karesi başta olacak şekilde:

1. `appstore_06.png` — "Anlık Güncel" (canlı veri rozeti + fiyat listesi)
2. `appstore_02.png` — Fiyat listesi ana ekranı
3. `appstore_03.png` — "Bir Dokunuş Uzağınızda" (kısayollar)
4. `appstore_05.png` — Harita / konum ekranı
5. `appstore_04.png` — "Adana'nın Kuyumcusu" (mağaza hikayesi)
6. `appstore_01.png` — Kapak (logo + tagline) — işlev göstermediği için sona

`appstore_01` bir kapak karesidir; işlevsel kare değildir. İlk sıraya işlevsel bir
kare koymak dönüşüm için daha iyidir.

## Play tarafı

Google Play görselleri **çevrilmez** — `efes_storage`'daki 1080×1920 orijinaller
ve 1024×500 feature graphic Play için birebir uygundur. App Store'da feature
graphic kavramı **yoktur**.

Metadata metinleri: `../../store_metadata.md`
