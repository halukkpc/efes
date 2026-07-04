// Uygulama ikonu kaynak görsellerini lotus logosundan üretir.
//
// Kullanım:  dart run tool/make_icon.dart
// Ardından:  dart run flutter_launcher_icons
//
// İki görsel üretir (1024×1024):
//  - assets/icon/app_icon.png            → koyu zeminli tam ikon (legacy)
//  - assets/icon/app_icon_foreground.png → şeffaf zeminli adaptive ön katman
//    (lotus geniş/kısa olduğundan tile'ı iyi doldurması için ~%78 genişlikte
//    ortalanır; kısa yükseklik sayesinde maske üstten/alttan kırpmaz)
import 'dart:io';

import 'package:image/image.dart' as img;

void main() {
  final logoBytes = File('assets/images/efes_logo.png').readAsBytesSync();
  final logo = img.decodePng(logoBytes);
  if (logo == null) {
    stderr.writeln('assets/images/efes_logo.png okunamadı');
    exit(1);
  }

  const size = 1024;

  img.Image compose(double widthFrac, img.ColorRgba8 bg) {
    final canvas = img.Image(width: size, height: size, numChannels: 4);
    img.fill(canvas, color: bg);
    final targetW = (size * widthFrac).round();
    final targetH = (targetW * logo.height / logo.width).round();
    final resized = img.copyResize(
      logo,
      width: targetW,
      height: targetH,
      interpolation: img.Interpolation.cubic,
    );
    img.compositeImage(
      canvas,
      resized,
      dstX: (size - targetW) ~/ 2,
      dstY: (size - targetH) ~/ 2,
    );
    return canvas;
  }

  Directory('assets/icon').createSync(recursive: true);

  // Koyu zemin — uygulamanın koyu tema arka planı (#0E1014).
  final dark = img.ColorRgba8(0x0E, 0x10, 0x14, 255);
  final transparent = img.ColorRgba8(0, 0, 0, 0);

  File(
    'assets/icon/app_icon.png',
  ).writeAsBytesSync(img.encodePng(compose(0.80, dark)));
  File(
    'assets/icon/app_icon_foreground.png',
  ).writeAsBytesSync(img.encodePng(compose(0.78, transparent)));

  stdout.writeln('OK: assets/icon/app_icon.png + app_icon_foreground.png');
}
