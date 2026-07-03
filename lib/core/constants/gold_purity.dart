/// Altın ayar ↔ milyem (binde saflık) tablosu — standart TR kuyumculuk değerleri.
///
/// Hem Ayar & Milyem rehberi (bilgi) hem de Altın Bozdurma hesap makinesi kullanır.
/// 24 ayar 1000 milyem kabul edilir (has = referans); diğerleri buna oranlanır,
/// böylece "24 Ayar" karşılığı has fiyatına eşit çıkar.
class GoldPurity {
  GoldPurity._();

  static const table = <GoldKarat>[
    GoldKarat(24, 1000, 'Has (saf) altın'),
    GoldKarat(22, 916, 'Bilezik / ziynet ayarı'),
    GoldKarat(18, 750, 'Beyaz/renkli takı'),
    GoldKarat(14, 585, 'Yaygın takı ayarı'),
    GoldKarat(8, 333, 'Düşük ayar takı'),
  ];

  /// Bozdurma hesabında ayar seçenekleri (yüksekten düşüğe).
  static List<int> get ayarChoices => table.map((k) => k.ayar).toList();

  static GoldKarat byAyar(int ayar) => table.firstWhere((k) => k.ayar == ayar);
}

/// Bir ayar satırı: [ayar] (24 üzerinden), [milyem] (binde saflık) ve kısa
/// [note] açıklama.
class GoldKarat {
  final int ayar;
  final int milyem;
  final String note;

  const GoldKarat(this.ayar, this.milyem, this.note);

  /// Saflık oranı (0–1) — 24 ayar (1000 milyem) referansına göre.
  double get purity => milyem / 1000;
}
