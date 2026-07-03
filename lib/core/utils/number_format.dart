// lib/core/utils/number_format.dart
//
// tr_TR sayı/para formatlayıcıları. Hepsi yalnızca String döner; çağıran taraf
// bu metni TabularFigures içeren bir TextStyle ile gösterir (dikey hizalama).
//
// tr_TR konvansiyonu: binlik ayıracı '.', ondalık ayıracı ','.
// NumberFormat'ın sayısal sembol verisi intl paketiyle derlenir; tarih
// formatının aksine ayrıca initializeDateFormatting çağrısı gerekmez.

import 'package:intl/intl.dart';

const _locale = 'tr_TR';

/// U+2212 — tipografik eksi (klavye '-' yerine, hizalama ve okunurluk için).
const _minus = '−';

final NumberFormat _moneyFormat = NumberFormat('#,##0.00', _locale);
final NumberFormat _money4Format = NumberFormat('#,##0.0000', _locale);
final NumberFormat _percentFormat = NumberFormat('#,##0.00', _locale);
final NumberFormat _wholeFormat = NumberFormat('#,##0', _locale);

/// `₺4.187,40` — sembol önde (tr_TR varsayılanı sembolü arkaya alır, bu yüzden
/// elle ekliyoruz).
String formatTRY(double v) => '₺${_moneyFormat.format(v)}';

/// `₺46,6619` — 4 ondalıklı. Truncgil alış/satış makası çok küçük olduğundan
/// (döviz için ~1 kuruş), makası görünür kılmak için dövizde kullanılır.
String formatTRY4(double v) => '₺${_money4Format.format(v)}';

/// `$4.178,50` — dolar bazlı (uluslararası ons altın USD ile kote edilir).
/// Binlik/ondalık ayıracı yine tr_TR (`.` / `,`); yalnızca sembol farklı.
String formatUSD(double v) => '\$${_moneyFormat.format(v)}';

/// `%2,34` — işaretsiz (büyüklük). Yön/işaret çağıran tarafta (örn. ChangePill)
/// gösterilir.
String formatPercent(double v) => '%${_percentFormat.format(v.abs())}';

/// `+₺1.240` veya `−₺320` — işaretli para değişimi. Eksi için U+2212 kullanılır.
String formatChange(double v) {
  final sign = v < 0 ? _minus : '+';
  return '$sign₺${_wholeFormat.format(v.abs())}';
}

/// `10,5` / `12` / `3.000` — portföy miktarı. `decimals` ondalık basamak üst
/// sınırıdır; gereksiz sıfırlar gösterilmez.
String formatAmount(double v, {int decimals = 2}) {
  final pattern = decimals > 0 ? '#,##0.${'#' * decimals}' : '#,##0';
  return NumberFormat(pattern, _locale).format(v);
}
