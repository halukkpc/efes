/// Varlık kategorisi — ikon ve bölüm başlığı gösterimi bu değere göre değişir.
enum AssetCategory {
  gold, // altın (gram, çeyrek, yarım, tam, ata)
  metal, // değerli maden — altın dışı (gümüş; ileride platin/paladyum)
  currency, // döviz (USD/TRY, EUR/TRY, GBP/TRY)
  parity, // parite (EUR/USD vb.) — MVP'de yok, ileride kullanılacak
}
