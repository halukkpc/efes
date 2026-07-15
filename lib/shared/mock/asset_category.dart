/// Varlık kategorisi — ikon gösterimi bu değere göre değişir.
///
/// `currency` (döviz) ve `parity` (parite) v16'da kaldırıldı: döviz kalemleri
/// uygulamadan çıkarıldı (bkz. kRemovedAssetsV16), parite ise hiç kullanılmadı.
/// Geri gelirlerse enum'a eklemek yeterli — DB'de kategori index değil İSİM
/// olarak saklanıyor (bkz. AssetCategoryConverter), o yüzden değer çıkarmak
/// mevcut kurulumları bozmaz.
enum AssetCategory {
  gold, // altın (has, 22/24 ayar gram, çeyrek, yarım, tam)
  metal, // değerli maden — altın dışı (gümüş; ileride platin/paladyum)
}
