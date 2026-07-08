/// Basit semantik sürüm karşılaştırma yardımcıları — paketsiz, saf Dart,
/// kolayca test edilebilir.
///
/// "major.minor.patch" bekler. Fazladan parçalar (ör. build eki `+3` veya
/// `-beta`) yok sayılır: yalnızca ilk noktalı sayı grubu dikkate alınır. Eksik
/// parçalar 0 kabul edilir ("1.2" == "1.2.0"). Sayısal olmayan parça 0 sayılır.
class AppVersion {
  AppVersion._();

  /// [a] < [b] ise negatif, eşitse 0, [a] > [b] ise pozitif döner.
  static int compare(String a, String b) {
    final pa = _parse(a);
    final pb = _parse(b);
    final len = pa.length > pb.length ? pa.length : pb.length;
    for (var i = 0; i < len; i++) {
      final x = i < pa.length ? pa[i] : 0;
      final y = i < pb.length ? pb[i] : 0;
      if (x != y) return x < y ? -1 : 1;
    }
    return 0;
  }

  /// [current] sürümü [minimum]'dan küçük mü (yani güncelleme zorunlu mu).
  static bool isBelow(String current, String minimum) =>
      compare(current, minimum) < 0;

  /// "1.2.3+4" / "1.2.3-beta" → [1, 2, 3]. Build/pre-release ekini atar.
  static List<int> _parse(String version) {
    final core = version.trim().split(RegExp(r'[+\- ]')).first;
    return core
        .split('.')
        .map((p) => int.tryParse(p.trim()) ?? 0)
        .toList(growable: false);
  }
}
