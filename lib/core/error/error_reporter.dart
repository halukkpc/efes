import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../firebase_options.dart';

/// Yakalanmamış hataların tek toplanma noktası; Crashlytics'e bağlar.
///
/// Flutter'da yakalanmamış bir Dart exception'ı süreci ÇÖKERTMEZ — release'te
/// varsayılan davranış hatayı konsola basıp devam etmektir. Bu yüzden Play
/// Console'un Android Vitals'ı (yalnızca native çökmeleri görür) bu hataların
/// hiçbirini raporlamaz. Crashlytics tam da bu boşluğu kapatmak için var.
class ErrorReporter {
  const ErrorReporter._();

  /// Crashlytics kullanılabilir mi. [initCrashlytics] başarısız olursa false
  /// kalır ve tüm raporlama sessizce devre dışı kalır — uygulama çalışmaya
  /// devam eder.
  static bool _ready = false;

  /// Firebase'i başlatıp Crashlytics'i devreye alır.
  ///
  /// **Fail-open:** raporlamanın kurulamaması (ağ yok, google-services.json
  /// bozuk, vb.) uygulamayı ASLA engellememeli. Bu yüzden hatası yutulur;
  /// çağıranın try/catch'ine ihtiyacı yoktur.
  static Future<void> initCrashlytics() async {
    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      // Debug'da gönderme — kendi denemelerimiz gerçek kullanıcı raporlarının
      // arasına karışmasın. Test için `flutter run --release` gerekir.
      await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(
        !kDebugMode,
      );
      _ready = true;
    } catch (error, stack) {
      _ready = false;
      if (kDebugMode) debugPrint('Crashlytics kurulamadı: $error\n$stack');
    }
  }

  /// Global hata kancalarını kurar. `runApp`'ten ÖNCE çağrılmalı.
  static void install() {
    // Framework hataları: build/layout/paint sırasında atılanlar.
    FlutterError.onError = (details) {
      // presentError varsayılan davranış (debug'da kırmızı ekran, release'te
      // konsol) — onu koruyup üstüne kendi toplamamızı ekliyoruz.
      FlutterError.presentError(details);
      reportFlutterError(details);
    };

    // Framework dışında kalan, motora kadar ulaşan Dart hataları (ör. platform
    // kanalı callback'leri). true dönmek "bu hata işlendi" demek.
    PlatformDispatcher.instance.onError = (error, stack) {
      report(error, stack);
      return true;
    };

    // Bir widget build edilemediğinde yerine çizilen kutu. Debug'daki kırmızı
    // hata ekranına dokunmuyoruz — sadece release'te, kullanıcıya gri "hata
    // kutusu" göstermek yerine o parçayı sessizce gizliyoruz.
    if (!kDebugMode) {
      ErrorWidget.builder = (_) => const SizedBox.shrink();
    }
  }

  /// Framework hatalarına özel yol: [FlutterErrorDetails] kütüphane ve bağlam
  /// bilgisini de taşır ("widgets library", "during build"), düz [report]'ta
  /// bu kaybolurdu.
  static void reportFlutterError(FlutterErrorDetails details) {
    if (kDebugMode) {
      debugPrint('Yakalanmamış framework hatası: ${details.exception}');
    }
    if (!_ready) return;
    _guard(
      () => FirebaseCrashlytics.instance.recordFlutterError(
        details,
        // fatal DEĞİL: bu hatalar uygulamayı öldürmüyor, sadece bir widget
        // bozuluyor. fatal işaretlersek tek bir overflow hatası "crash-free
        // users" oranını düşürür ve metriği anlamsızlaştırır.
        fatal: false,
      ),
    );
  }

  /// Tek raporlama noktası.
  ///
  /// [fatal] yalnızca uygulamanın gerçekten kullanılamaz hale geldiği durumlar
  /// için (bkz. main.dart açılış hatası). Yakalanıp devam edilen hatalar
  /// non-fatal kalmalı, yoksa "crash-free users" oranı yalan söyler.
  static void report(Object error, StackTrace? stack, {bool fatal = false}) {
    if (kDebugMode) debugPrint('Yakalanmamış hata: $error\n$stack');
    if (!_ready) return;
    _guard(
      () =>
          FirebaseCrashlytics.instance.recordError(error, stack, fatal: fatal),
    );
  }

  /// Raporlamanın kendisi patlarsa hata işleyicisinin içinde hata oluşur ve
  /// döngüye girme riski doğar. Sessizce yut.
  static void _guard(void Function() body) {
    try {
      body();
    } catch (_) {
      // Bilinçli olarak boş: burada yapılabilecek hiçbir şey yok.
    }
  }
}
