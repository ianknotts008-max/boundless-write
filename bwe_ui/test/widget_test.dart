// Smoke tests for the Boundless Write splash screen.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bwe_ui/screens/splash_screen.dart';
import 'package:bwe_ui/widgets/boundless_logo.dart';

void main() {
  testWidgets('Splash shows Boundless Write branding while booting',
      (WidgetTester tester) async {
    var completed = false;
    await tester.pumpWidget(
      MaterialApp(
        home: SplashScreen(onComplete: () => completed = true),
      ),
    );

    expect(find.byType(BoundlessLogo), findsOneWidget);
    expect(find.text('BOUNDLESS'), findsOneWidget);
    expect(find.text('WRITE'), findsOneWidget);
    expect(find.text('UNIVERSAL DOCUMENT ENGINE'), findsOneWidget);
    expect(find.text('TAP TO SKIP'), findsOneWidget);

    // Mid-boot: a status message from the boot sequence is visible.
    await tester.pump(const Duration(seconds: 3));
    expect(find.text('LOADING DOCUMENT MATRIX'), findsOneWidget);
    expect(completed, isFalse);

    // The splash completes on its own after its full duration.
    await tester.pump(const Duration(seconds: 4));
    expect(completed, isTrue);
  });

  testWidgets('Tapping the splash skips ahead', (WidgetTester tester) async {
    var completed = false;
    await tester.pumpWidget(
      MaterialApp(
        home: SplashScreen(onComplete: () => completed = true),
      ),
    );

    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.byType(SplashScreen));
    // Anchor frame: the skip animation's ticker records its start time.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(completed, isTrue);
  });
}
