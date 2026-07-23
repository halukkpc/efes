# Efes — Mağaza Metadata Taslakları

App Store Connect ve Play Console'a kopyala-yapıştır için hazırlanmıştır.
Karakter sınırları alanların yanında; metinler sınırların altında doğrulandı.
Kural: hiçbir metinde "alın / satın / yatırım yapın" tarzı yönlendirme yok
(bkz. CLAUDE.md — kapsam dışı hatırlatma).

---

## Ortak

| Alan | Değer |
|---|---|
| Gizlilik politikası URL | `https://efes-price-proxy.haluk-kpc.workers.dev/privacy` |
| Kategori | Finans |
| Telif | © 2026 Logiko Studio |
| Yaş derecelendirme | 4+ / Herkes (anketteki tüm hassas içerik soruları: Hayır) |

---

## App Store Connect (tr-TR birincil)

### Ad — 30 karakter sınırı
```
Efes Kuyumculuk
```
(15 karakter. Ad benzersiz olmalı; alınmışsa alternatif: `Efes Kuyumculuk — Altın` 23)

### Alt başlık (Subtitle) — 30 karakter sınırı
```
Güncel altın fiyatları
```
(22 karakter)

### Tanıtım metni (Promotional Text) — 170 karakter sınırı
İncelemesiz güncellenebilir; kampanya/duyuru için kullanılabilir.
```
Has, gram, çeyrek, yarım ve tam altının güncel alış–satış fiyatları cebinizde. Sade, hızlı, reklamsız.
```
(101 karakter)

### Açıklama (Description) — 4000 karakter sınırı
```
Efes Kuyumculuk uygulaması, altın fiyatlarını sade ve hızlı bir şekilde takip etmeniz için tasarlandı. Reklam yok, hesap açma yok, karmaşa yok.

FİYATLAR
• 6 altın birimi bir arada: Has altın, 24 ayar gram, 22 ayar gram, çeyrek, yarım ve tam altın
• Alış ve satış fiyatları ile gün içi değişim yüzdesi
• Fiyatlar otomatik yenilenir; yenileme sıklığını ayarlardan seçebilirsiniz
• Sık baktığınız birimleri favorileyerek listenin en üstüne sabitleyin

HER KOŞULDA GÜVENİLİR GÖSTERİM
• İnternet kesildiğinde son alınan fiyatlar ekranda kalır; bağlantı durumu açıkça belirtilir
• Veri eskidiğinde fiyatların üzerinde uyarı rozeti görünür — asla bayat fiyatı güncelmiş gibi göstermez
• Artış ve düşüş yalnızca renkle değil, ok ve işaretle de gösterilir

MAĞAZA BİLGİLERİ
• Efes Kuyumculuk mağazasının çalışma saatleri ve anlık açık/kapalı durumu
• Tek dokunuşla telefon araması veya WhatsApp mesajı
• Mağaza konumu ve yol tarifi

SADE VE HIZLI
• Açık ve koyu tema
• Türkçe arayüz
• Reklamsız, bildirimsiz, dikkat dağıtmayan tasarım

Fiyat verileri herkese açık kaynaklardan alınır ve bilgilendirme amaçlıdır; yatırım tavsiyesi değildir. Güncel işlem fiyatları için mağazamıza danışabilirsiniz.

Bu uygulama, Efes Kuyumculuk müşterileri için Logiko Studio tarafından geliştirilmiştir.
```
(~1.250 karakter)

### Anahtar kelimeler (Keywords) — 100 karakter sınırı, virgülle ayrık
Addaki kelimeler ("efes", "kuyumculuk") tekrar edilmez; Türkçe karakterli ve
karaktersiz varyantlar birlikte verildi.
```
altın,altin,fiyat,kuyumcu,gram,çeyrek,ceyrek,yarım,tam,has,güncel,takip,sarrafiye,adana
```
(87 karakter)

### Sürüm notu (What's New) — ilk sürüm için
```
Efes Kuyumculuk uygulamasının ilk sürümü.
```

### Destek URL'si (zorunlu alan)
```
https://www.instagram.com/efesjewelry
```
(Karar 23 Tem 2026: Instagram profili kullanılacak — mağazanın aktif kanalı.
İleride worker'a `/destek` sayfası eklenirse burası güncellenebilir.)

### App Privacy (nutrition label) beyanı
- **Data collected:** Diagnostics → Crash Data
- Linked to user: **No** · Used for tracking: **No**
- Diğer tüm kategoriler: toplanmıyor
(Gerekçe: yalnızca Firebase Crashlytics; Analytics kapalı — bkz. memory p0-release-prep)

### Ekran görüntüleri — iPhone 6.9" zorunlu set (1320×2868)
Önerilen 4-5 kare: Fiyatlar (ana ekran) · stale/offline rozeti · favori üste
sabitleme · İletişim/harita · koyu tema. (Build TestFlight'a düşünce cihazdan alınır.)

---

## Play Console (Google Play)

### Kısa açıklama — 80 karakter sınırı
```
Altın fiyatlarını sade, hızlı ve reklamsız takip edin.
```
(54 karakter)

### Uzun açıklama — 4000 karakter sınırı
App Store açıklamasının aynısı kullanılır (yukarıdaki Description bloğu).

### Data Safety formu
Ayrıntılı doldurma rehberi memory `p0-release-prep` madde 1'de:
Crash logs → toplanıyor, paylaşılmıyor, Diagnostics, zorunlu, HTTPS.
