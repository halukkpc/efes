import 'dart:ui' show PlatformDispatcher;

import 'package:efes/core/constants/app_strings.dart';
import 'package:efes/core/error/error_reporter.dart';
import 'package:efes/core/error/startup_failure_app.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('StartupFailureApp hiçbir servise bağımlı olmadan çizilir', (
    tester,
  ) async {
    // Kasıtlı olarak setupLocator() ÇAĞIRMIYORUZ — bu ekranın var oluş sebebi
    // DI'ın patlamış olması. sl<> okusaydı burada patlardı.
    await tester.pumpWidget(const StartupFailureApp());

    expect(find.text(AppStrings.startupErrorTitle), findsOneWidget);
    expect(find.text(AppStrings.startupErrorBody), findsOneWidget);
  });

  testWidgets('install() FlutterError.onError kancasını kurar', (tester) async {
    // install() global'leri değiştirir; sızarsa sonraki testlerin hatalarını
    // yutar. Hepsini geri al.
    final originalFlutterError = FlutterError.onError;
    final originalPlatformError = PlatformDispatcher.instance.onError;
    final originalErrorWidget = ErrorWidget.builder;
    addTearDown(() {
      FlutterError.onError = originalFlutterError;
      PlatformDispatcher.instance.onError = originalPlatformError;
      ErrorWidget.builder = originalErrorWidget;
    });

    ErrorReporter.install();

    expect(FlutterError.onError, isNot(originalFlutterError));
    expect(PlatformDispatcher.instance.onError, isNotNull);
  });
}
