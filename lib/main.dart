import 'dart:async';

import 'package:flutter/material.dart';

import 'app.dart';
import 'core/database/database.dart';
import 'core/di/service_locator.dart';
import 'core/error/error_reporter.dart';
import 'core/error/startup_failure_app.dart';
import 'core/settings/settings_controller.dart';

Future<void> main() async {
  // runZonedGuarded: hiçbir yerde yakalanmayan async hataları (Timer,
  // Future.microtask vb.) toplar. Binding ve runApp aynı zone içinde olmalı,
  // bu yüzden ensureInitialized de buraya alındı.
  runZonedGuarded(() async {
    WidgetsFlutterBinding.ensureInitialized();
    ErrorReporter.install();
    // Fail-open: kendi try/catch'i var, patlarsa raporlama sessizce kapanır
    // ama uygulama açılmaya devam eder.
    await ErrorReporter.initCrashlytics();

    try {
      await setupLocator();
      // Varlık metadata'sını ilk açılışta bir kez tohla (idempotent).
      await sl<AssetsDao>().seedIfEmpty(kSeedAssets);
      // Kaydedilmiş ayarları (tema + yenileme sıklığı) ilk kareden önce yükle.
      await sl<SettingsController>().load();
    } catch (error, stack) {
      // Hazırlık patlarsa runApp hiç çağrılmaz ve kullanıcı SİYAH ekranda
      // kalırdı. Bunun yerine açıklayıcı bir ekran göster. Uygulama gerçekten
      // kullanılamaz durumda olduğu için tek fatal rapor noktası burası.
      ErrorReporter.report(error, stack, fatal: true);
      runApp(const StartupFailureApp());
      return;
    }

    runApp(const EfesApp());
  }, (error, stack) => ErrorReporter.report(error, stack));
}
