import 'app_strings.dart';

/// Efes Kuyumculuk mağaza iletişim bilgileri — İletişim sayfası bunu okur.
/// Sabit veri; UI metinleri [AppStrings]'te, burada yalnızca mağazaya özel
/// değerler ve türetilen URI'ler var.
class ShopInfo {
  ShopInfo._();

  static const name = 'Efes Kuyumculuk';
  static const address =
      'Kuruköprü, Sefa Özler Cd. No 14/B, 01060 Seyhan/Adana';

  /// Ekranda gösterilen okunur telefon; [phoneDial] aramada kullanılır.
  static const phoneDisplay = '0322 363 53 21';
  static const phoneDial = '+903223635321';

  /// WhatsApp cep numarası — okunur gösterim + wa.me için ülke kodlu (+/boşluksuz).
  static const whatsappDisplay = '0544 231 17 11';
  static const whatsappDial = '905442311711';

  static const instagramHandle = 'efesjewelry';

  /// tel: — telefon uygulamasında numarayı açar.
  static Uri get phoneUri => Uri(scheme: 'tel', path: phoneDial);

  /// WhatsApp sohbeti (wa.me) — WhatsApp uygulamasında/webinde açılır.
  static Uri get whatsappUri => Uri.parse('https://wa.me/$whatsappDial');

  /// Instagram profili — uygulamada/tarayıcıda açılır.
  static Uri get instagramUri =>
      Uri.parse('https://www.instagram.com/$instagramHandle');

  static String get instagramDisplay => '@$instagramHandle';

  /// Google Maps arama linki — API anahtarı gerektirmez, harici uygulamada/
  /// tarayıcıda mağazanın konumunu (ve yol tarifini) açar.
  static Uri get mapsUri => Uri.parse(
    'https://www.google.com/maps/search/?api=1'
    '&query=${Uri.encodeComponent('$name $address')}',
  );

  /// Haftalık çalışma saatleri — Pazartesi→Pazar (DateTime.weekday sırası).
  static const hours = <ShopHours>[
    ShopHours(DateTime.monday, 'Pazartesi', 510, 1110), // 08:30–18:30
    ShopHours(DateTime.tuesday, 'Salı', 510, 1110),
    ShopHours(DateTime.wednesday, 'Çarşamba', 510, 1110),
    ShopHours(DateTime.thursday, 'Perşembe', 510, 1110),
    ShopHours(DateTime.friday, 'Cuma', 510, 1110),
    ShopHours(DateTime.saturday, 'Cumartesi', 540, 1020), // 09:00–17:00
    ShopHours(DateTime.sunday, 'Pazar', null, null), // Kapalı
  ];

  /// Verilen (ya da şimdiki) zamanın gününe ait saatler.
  static ShopHours todayHours([DateTime? now]) {
    final d = now ?? DateTime.now();
    return hours.firstWhere((h) => h.weekday == d.weekday);
  }

  /// Verilen (ya da şimdiki) an mağaza açık mı?
  static bool isOpenNow([DateTime? now]) {
    final d = now ?? DateTime.now();
    final h = todayHours(d);
    if (h.isClosed) return false;
    final minutes = d.hour * 60 + d.minute;
    return minutes >= h.openMinutes! && minutes < h.closeMinutes!;
  }
}

/// Bir günün çalışma saatleri. Dakikalar gece yarısından itibaren (08:30 = 510);
/// [openMinutes] null ise o gün kapalı.
class ShopHours {
  /// DateTime.weekday ile eşleşir (1 = Pazartesi … 7 = Pazar).
  final int weekday;
  final String label;
  final int? openMinutes;
  final int? closeMinutes;

  const ShopHours(
    this.weekday,
    this.label,
    this.openMinutes,
    this.closeMinutes,
  );

  bool get isClosed => openMinutes == null;

  static String _fmt(int m) {
    final h = (m ~/ 60).toString().padLeft(2, '0');
    final min = (m % 60).toString().padLeft(2, '0');
    return '$h:$min';
  }

  /// "08:30–18:30" ya da kapalı günlerde [AppStrings.shopClosed].
  String get rangeText => isClosed
      ? AppStrings.shopClosed
      : '${_fmt(openMinutes!)}–${_fmt(closeMinutes!)}';
}
