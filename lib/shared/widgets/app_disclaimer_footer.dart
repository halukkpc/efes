import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart' show Ticker;

import '../../core/constants/app_strings.dart';
import '../../core/theme/app_theme.dart';

/// Her ekranın (açılış hariç) en altında görünen mağaza bilgilendirme şeridi.
/// Metin sağdan sola sürekli kayar (marquee) — dikkat çeker, yer kaplamaz.
///
/// SafeArea İÇERMEZ — kullanım yerine göre ayarlanır: RootShell'de alt
/// navigasyonun üstünde (nav zaten alt çentiği tüketir), alt sayfalarda ise
/// `SafeArea(top: false, ...)` ile sarılarak `bottomNavigationBar` olarak.
class AppDisclaimerFooter extends StatelessWidget {
  const AppDisclaimerFooter({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        // Üstteki marka şeridiyle uyumlu panel tonu — ekranın alt sınırını
        // gövdeden görsel olarak ayırır.
        color: colors.controlSurface,
        border: Border(top: BorderSide(color: colors.divider, width: 1)),
      ),
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.s2),
      child: _Marquee(
        text: AppStrings.storeDisclaimer,
        // Marka şeridindeki "EFES KUYUMCULUK" ile aynı renk (altın/accent).
        style: AppTypography.caption(colors.accent),
      ),
    );
  }
}

/// Metni sağdan sola sürekli kaydıran basit marquee. İki kopya + boşlukla
/// kesintisiz döngü kurar; genişlik/yükseklik ilk karede ölçülür.
class _Marquee extends StatefulWidget {
  final String text;
  final TextStyle style;

  const _Marquee({required this.text, required this.style});

  @override
  State<_Marquee> createState() => _MarqueeState();
}

class _MarqueeState extends State<_Marquee>
    with SingleTickerProviderStateMixin {
  // AnimationController.repeat() değerini duvar saati (elapsed time) üzerinden
  // hesaplar: sayfa yenilemesi gibi ağır bir frame'in ardından ticker "arada
  // kalan" mesafeyi tek karede telafi eder, bu da anlık bir hızlanma gibi
  // görünür. Bunun yerine her karede geçen süreyi (dt) kendimiz ölçüp üst
  // sınır koyuyoruz: uzun bir jank olsa bile o karede yalnızca sınırlı kadar
  // ilerleriz — hız sabit kalır, en kötü ihtimalle kısa bir duraksama olur.
  late final Ticker _ticker = createTicker(_onTick);
  Duration? _lastElapsed;
  double _offset = 0;

  double _textWidth = 0;
  double _textHeight = 18;

  /// İki metin kopyası arasındaki boşluk (px).
  static const double _gap = 64;

  /// Kayma hızı (px/sn) — sakin, okunur bir tempo.
  static const double _speed = 45;

  /// Bir karede ilerlenebilecek azami süre — jank sonrası telafi sıçramasını
  /// (dolayısıyla algılanan "hızlanma"yı) engeller.
  static const Duration _maxFrameDelta = Duration(milliseconds: 50);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _measure());
  }

  void _measure() {
    final tp = TextPainter(
      text: TextSpan(text: widget.text, style: widget.style),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout();
    if (!mounted) return;
    setState(() {
      _textWidth = tp.width;
      _textHeight = tp.height;
    });
    _ticker.start();
  }

  void _onTick(Duration elapsed) {
    final last = _lastElapsed;
    var dt = last == null ? Duration.zero : elapsed - last;
    if (dt > _maxFrameDelta) dt = _maxFrameDelta;
    _lastElapsed = elapsed;
    final span = _textWidth + _gap;
    if (span <= 0) return;
    setState(() {
      _offset = (_offset + _speed * dt.inMicroseconds / 1e6) % span;
    });
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Ölçülene kadar sabit tek satır (kısa bir an).
    if (_textWidth == 0) {
      return Text(
        widget.text,
        style: widget.style,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      );
    }

    final copy = Text(
      widget.text,
      style: widget.style,
      maxLines: 1,
      softWrap: false,
    );

    final span = _textWidth + _gap;

    return SizedBox(
      height: _textHeight,
      child: ClipRect(
        child: LayoutBuilder(
          builder: (context, constraints) {
            // Sabit 2 kopya, ekran metinden genişse bir noktada tükenip
            // "boşluk → birden ileri zıplama" hissi veriyordu. Ekranı +1
            // fazladan tur kadar dolduracak sayıda kopya üretmek bunu kesin
            // çözer — kaç ekran genişliği olursa olsun hep yeterli içerik var.
            final copyCount = (constraints.maxWidth / span).ceil() + 2;
            return OverflowBox(
              maxWidth: double.infinity,
              alignment: Alignment.centerLeft,
              child: Transform.translate(
                offset: Offset(-_offset, 0),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (var i = 0; i < copyCount; i++) ...[
                      if (i > 0) const SizedBox(width: _gap),
                      copy,
                    ],
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
