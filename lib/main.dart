import 'package:flutter/material.dart';

import 'app.dart';
import 'core/database/database.dart';
import 'core/di/service_locator.dart';
import 'core/settings/settings_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await setupLocator();
  // Varlık metadata'sını ilk açılışta bir kez tohla (idempotent).
  await sl<AssetsDao>().seedIfEmpty(kSeedAssets);
  // Kaydedilmiş ayarları (tema + yenileme sıklığı) ilk kareden önce yükle.
  await sl<SettingsController>().load();
  runApp(const EfesApp());
}
