// Copied into integration_test/ in the isolated screenshot CI checkout only.
// Uses the real DentaWise widgets, no production app or persisted user data modified.
import 'package:dentawise/main.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

class ScreenshotStorage implements WorkspaceStorage {
  @override
  Future<String?> read() async => null;
  @override
  Future<void> write(String value) async {}
}

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('Capture actual iOS screens using the fictional workspace', (tester) async {
    await tester.pumpWidget(DentaWiseApp(storage: ScreenshotStorage()));
    await tester.pumpAndSettle();
    expect(find.text('Explore sample workspace'), findsOneWidget);
    await binding.takeScreenshot('00-onboarding');
    await tester.tap(find.text('Explore sample workspace'));
    await tester.pumpAndSettle();
    expect(find.text(r'$2,305.00'), findsOneWidget);
    await binding.takeScreenshot('01-dashboard');

    Future<void> tab(String label) async {
      expect(find.byType(CupertinoTabBar), findsOneWidget);
      await tester.tap(find.descendant(of: find.byType(CupertinoTabBar), matching: find.text(label)));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }

    await tab('Estimate');
    final result = find.text('Estimated out-of-pocket');
    await tester.scrollUntilVisible(result, 180, scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
    expect(result, findsOneWidget);
    await binding.takeScreenshot('02-estimator');
    await tab('Benefits');
    expect(find.text('My benefits'), findsOneWidget);
    await binding.takeScreenshot('03-benefits');
    await tab('Expenses');
    expect(find.text('Dental expenses'), findsOneWidget);
    await binding.takeScreenshot('04-expenses');
    await tab('More');
    await tester.ensureVisible(find.text('Privacy & data'));
    await tester.tap(find.text('Privacy & data'));
    await tester.pumpAndSettle();
    expect(find.text('Privacy & data'), findsOneWidget);
    await binding.takeScreenshot('05-privacy');
    expect(tester.takeException(), isNull);
  });
}
