import 'package:flutter/material.dart';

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
  late final AnimationController _controller = AnimationController(vsync: this);

  double _textWidth = 0;
  double _textHeight = 18;

  /// İki metin kopyası arasındaki boşluk (px).
  static const double _gap = 64;

  /// Kayma hızı (px/sn) — sakin, okunur bir tempo.
  static const double _speed = 45;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _measureAndStart());
  }

  void _measureAndStart() {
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
    final periodMs = ((_textWidth + _gap) / _speed * 1000).round();
    _controller
      ..duration = Duration(milliseconds: periodMs)
      ..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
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

    final span = _textWidth + _gap;
    final copy = Text(
      widget.text,
      style: widget.style,
      maxLines: 1,
      softWrap: false,
    );

    return SizedBox(
      height: _textHeight,
      child: ClipRect(
        child: OverflowBox(
          maxWidth: double.infinity,
          alignment: Alignment.centerLeft,
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, child) => Transform.translate(
              offset: Offset(-_controller.value * span, 0),
              child: child,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                copy,
                const SizedBox(width: _gap),
                copy,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
