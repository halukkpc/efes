import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show RenderProxyBox;
import 'package:flutter/scheduler.dart' show Ticker;

import '../../core/constants/app_strings.dart';
import '../../core/theme/app_theme.dart';

/// Her ekranın (açılış hariç) en altında görünen mağaza bilgilendirme şeridi.
/// Metin sağdan sola sürekli kayar (marquee) — dikkat çeker, yer kaplamaz.
///
/// SafeArea İÇERMEZ — kullanım yerine göre çağıran taraf sarmalı (RootShell'de
/// `SafeArea(top: false, ...)` ile; alt sayfalarda da aynı şekilde). Kendi
/// başına sarmazsa alt sistem çentiği (gesture nav bar) altında kesilir.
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
        // Paylaşılan caption boyutundan (12) bir tık büyük — genel caption
        // stilini etkilememesi için burada override edilir.
        style: AppTypography.caption(colors.accent).copyWith(fontSize: 13),
      ),
    );
  }
}

/// Metni sağdan sola sürekli kaydıran basit marquee. Kopyalar + boşlukla
/// kesintisiz döngü kurar.
///
/// Genişlik/yükseklik TextPainter ile DEĞİL, ilk kopyanın gerçek çizilmiş
/// boyutundan ([_MeasureSize]) okunur. TextPainter ölçümü ekrandaki Text'ten
/// ayrışabiliyordu (sistem yazı boyutu/textScaler uygulanmıyor, google_fonts
/// fontu ölçümden SONRA asenkron yüklenince metrikler değişiyor) — sarma
/// noktası bu farka denk gelince metin her turda bir kez sola "zıplıyordu".
/// Çizilen boyut kaynak alınınca ölçüm tanım gereği hiç ayrışamaz; font/ölçek
/// sonradan değişse bile yeni boyut aynı mekanizmayla gelir, döngü kendini
/// düzeltir.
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

  /// İlk kopyanın çizilmiş boyutu her değiştiğinde çağrılır — ilk yerleşimde
  /// (ticker'ı başlatır) ve sonradan font/sistem yazı boyutu değişip metin
  /// yeniden yerleştiğinde (span'ı günceller, döngü dikişsiz kalır).
  void _onCopySize(Size size) {
    if (!mounted) return;
    if (size.width == _textWidth && size.height == _textHeight) return;
    setState(() {
      _textWidth = size.width;
      _textHeight = size.height;
      // span küçüldüyse ofset yeni aralığın dışında kalmasın (tek karelik
      // taşma bile görünür bir sıçrama yapar).
      final span = _textWidth + _gap;
      if (span > 0) _offset %= span;
    });
    if (_textWidth > 0 && !_ticker.isActive) _ticker.start();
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
    final copy = Text(
      widget.text,
      style: widget.style,
      maxLines: 1,
      softWrap: false,
    );

    final span = _textWidth + _gap;

    return SizedBox(
      // İlk yerleşimde varsayılan yükseklik; _onCopySize gerçek değeri getirir.
      height: _textHeight,
      child: ClipRect(
        child: LayoutBuilder(
          builder: (context, constraints) {
            // Sabit 2 kopya, ekran metinden genişse bir noktada tükenip
            // "boşluk → birden ileri zıplama" hissi veriyordu. Ekranı +1
            // fazladan tur kadar dolduracak sayıda kopya üretmek bunu kesin
            // çözer — kaç ekran genişliği olursa olsun hep yeterli içerik var.
            //
            // Genişlik henüz ölçülmediyse (ilk kare) tek kopya yeter — hem
            // ölçüm için gerekli, hem de span'sız kopya sayısı hesaplanamaz.
            final copyCount = _textWidth == 0
                ? 1
                : (constraints.maxWidth / span).ceil() + 2;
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
                      // Ölçüm HEP ilk kopyadan — hepsi aynı metin/stil, aynı
                      // genişlik. OverflowBox içinde kısıt sonsuz olduğundan
                      // buradaki yerleşim metnin gerçek (kırpılmamış) genişliği.
                      if (i == 0)
                        _MeasureSize(onChange: _onCopySize, child: copy)
                      else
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

/// Çocuğunun yerleşim sonrası gerçek boyutunu bildirir. Boyut yalnızca
/// değiştiğinde, frame sonunda (layout sırasında setState yasak) çağrılır.
class _MeasureSize extends SingleChildRenderObjectWidget {
  final ValueChanged<Size> onChange;

  const _MeasureSize({required this.onChange, required Widget child})
    : super(child: child);

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderMeasureSize(onChange);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderMeasureSize renderObject,
  ) {
    renderObject.onChange = onChange;
  }
}

class _RenderMeasureSize extends RenderProxyBox {
  ValueChanged<Size> onChange;
  Size? _reported;

  _RenderMeasureSize(this.onChange);

  @override
  void performLayout() {
    super.performLayout();
    if (_reported == size) return;
    _reported = size;
    final reportedSize = size;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // attached kontrolü: callback frame sonunda çalışır, widget bu arada
      // ağaçtan sökülmüş olabilir.
      if (attached) onChange(reportedSize);
    });
  }
}
