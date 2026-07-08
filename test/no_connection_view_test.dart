// NoConnectionView widget testi — retry callback, loading state, double-tap guard.
// flutter test test/no_connection_view_test.dart

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:efes/core/constants/app_strings.dart';
import 'package:efes/core/theme/app_theme.dart';
import 'package:efes/core/widgets/no_connection_view.dart';

Widget _wrap(Widget child) => MaterialApp(
  theme: AppTheme.light(),
  home: Scaffold(body: child),
);

void main() {
  testWidgets('başlık, açıklama ve buton görünür', (tester) async {
    await tester.pumpWidget(_wrap(NoConnectionView(onRetry: () {})));

    expect(find.text(AppStrings.noConnectionTitle), findsOneWidget);
    expect(find.text(AppStrings.noConnectionMessage), findsOneWidget);
    expect(find.text(AppStrings.noConnectionRetry), findsOneWidget);
  });

  testWidgets('butona basınca onRetry çağrılır ve loading gösterilir', (
    tester,
  ) async {
    var retryCount = 0;
    await tester.pumpWidget(
      _wrap(NoConnectionView(onRetry: () => retryCount++)),
    );

    await tester.tap(find.text(AppStrings.noConnectionRetry));
    await tester.pump(); // setState(_isRetrying = true)

    expect(retryCount, 1);
    // Loading state: metin gitti, spinner geldi.
    expect(find.text(AppStrings.noConnectionRetry), findsNothing);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    // Loading penceresi kapansın (900ms) — pending timer bırakma.
    await tester.pump(const Duration(milliseconds: 1000));
    expect(find.text(AppStrings.noConnectionRetry), findsOneWidget);
  });

  testWidgets('loading sırasında çift dokunma yeni retry tetiklemez', (
    tester,
  ) async {
    var retryCount = 0;
    await tester.pumpWidget(
      _wrap(NoConnectionView(onRetry: () => retryCount++)),
    );

    // İlk dokunma.
    await tester.tap(find.text(AppStrings.noConnectionRetry));
    await tester.pump();
    expect(retryCount, 1);

    // Loading sürerken tekrar dokun — buton disabled, spinner var; sayaç artmaz.
    await tester.tap(
      find.byType(CircularProgressIndicator),
      warnIfMissed: false,
    );
    await tester.pump();
    expect(retryCount, 1);

    await tester.pump(const Duration(milliseconds: 1000));
  });
}
