import 'package:flutter/material.dart';

import 'core/constants/app_strings.dart';
import 'core/theme/app_theme.dart';
import 'root_shell.dart';

/// Uygulama kökü. Koyu tema sabit (themeMode.dark).
/// Not: Tasarım Material 2 varsayıyordu; Flutter 3.44'te useMaterial3 deprecate
/// olduğu için flag bırakıldı (varsayılan Material 3). UI token tabanlı olduğundan
/// görsel etki yok.
class EfesApp extends StatelessWidget {
  const EfesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppStrings.appTitle,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.dark,
      locale: const Locale('tr', 'TR'),
      home: const RootShell(),
    );
  }
}
