import 'dart:convert';

import 'package:dentawise/core.dart';
import 'package:dentawise/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/cupertino.dart';
import 'package:flutter_test/flutter_test.dart';

class MemoryStorage implements WorkspaceStorage {
  String? value;
  @override
  Future<String?> read() async => value;
  @override
  Future<void> write(String snapshot) async { value = snapshot; }
  Workspace get workspace => Workspace.fromJson(jsonDecode(value!) as Map<String, dynamic>);
}

Future<void> launch(WidgetTester tester, MemoryStorage storage, {Size size = const Size(430, 950), bool chooseSample = true}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(DentaWiseApp(storage: storage));
  await tester.pumpAndSettle();
  if (chooseSample && find.text('Explore sample workspace').evaluate().isNotEmpty) {
    await tester.tap(find.text('Explore sample workspace'));
    await tester.pumpAndSettle();
  }
}

Future<void> tab(WidgetTester tester, String label) async {
  await tester.tap(find.widgetWithText(NavigationDestination, label));
  await tester.pumpAndSettle();
}

Future<void> fill(WidgetTester tester, String label, String value) async {
  final field = find.byWidgetPredicate((w) => w is TextField && w.decoration?.labelText == label);
  await tester.ensureVisible(field);
  await tester.enterText(field, value);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Onboarding meets iOS target-size, label and text contrast guidelines', (tester) async {
    final handle = tester.ensureSemantics();
    try {
      await launch(tester, MemoryStorage(), chooseSample: false);
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      if (kIsWeb) {
        // Flutter 3.35.7's pixel contrast guideline disposes the CanvasKit
        // image before accessing its dimensions. Preserve the on-device
        // rendered-pixel test and independently verify web onboarding colors.
        double contrast(Color foreground, Color background) {
          final a = foreground.computeLuminance();
          final b = background.computeLuminance();
          return ((a > b ? a : b) + 0.05) / ((a < b ? a : b) + 0.05);
        }
        for (final pair in [
          (ink, bg),
          (muted, bg),
          (muted, Colors.white),
          (muted, pale),
          (teal, bg),
          (teal, Colors.white),
          (Colors.white, teal),
        ]) {
          expect(contrast(pair.$1, pair.$2), greaterThanOrEqualTo(4.5));
        }
      } else {
        await expectLater(tester, meetsGuideline(textContrastGuideline));
      }
    } finally {
      handle.dispose();
    }
  }, variant: TargetPlatformVariant({TargetPlatform.iOS}));

  testWidgets('Onboarding remains actionable at 200 percent text size', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2.0;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await launch(tester, MemoryStorage(), size: const Size(390, 844), chooseSample: false);
    expect(find.text('Plan your dental costs'), findsOneWidget);
    final choice = find.text('Start a blank workspace');
    await tester.scrollUntilVisible(choice, 200, scrollable: find.byType(Scrollable).first);
    expect(choice, findsOneWidget);
    await tester.ensureVisible(choice);
    expect(tester.takeException(), isNull);
    final privacy = find.text('Privacy policy');
    await tester.scrollUntilVisible(privacy, 200, scrollable: find.byType(Scrollable).first);
    expect(privacy, findsOneWidget);
    expect(tester.takeException(), isNull);
  }, variant: TargetPlatformVariant({TargetPlatform.iOS}));

  testWidgets('Private planning compares two independent estimates without storing data', (tester) async {
    final storage=MemoryStorage();
    await launch(tester,storage,size:const Size(600,1400),chooseSample:false);
    await tester.tap(find.text('Plan privately'));
    await tester.pumpAndSettle();
    expect(find.text('Private planner'),findsOneWidget);
    await fill(tester,'Quote (CAD)','1000');
    await fill(tester,'Eligible fee (CAD)','800');
    await fill(tester,'Annual benefit maximum (CAD)','2000');
    await fill(tester,'Benefits already used (CAD)','740');
    await fill(tester,'Coverage rate (%)','80');
    await fill(tester,'Remaining deductible (CAD)','50');
    await tester.scrollUntilVisible(find.text('Estimated out-of-pocket'),180,scrollable:find.byType(Scrollable).first);
    expect(find.text(r'$400.00'),findsOneWidget);
    await tester.ensureVisible(find.text('Scenario B'));
    await tester.tap(find.text('Scenario B'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(SwitchListTile));
    await tester.pumpAndSettle();
    await fill(tester,'Quote (CAD)','500');
    await tester.scrollUntilVisible(find.text('Scenario comparison'),180,scrollable:find.byType(Scrollable).first);
    expect(find.text('Scenario A · \$400.00'),findsOneWidget);
    expect(find.text('Scenario B · \$500.00'),findsOneWidget);
    expect(storage.value,isNull);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Plan privately'));
    await tester.tap(find.text('Plan privately'));
    await tester.pumpAndSettle();
    expect(find.text('Estimated out-of-pocket'),findsNothing);
    expect(storage.value,isNull);
    expect(tester.takeException(),isNull);
  });
  testWidgets('First launch offers a blank workspace that persists', (tester) async {
    final storage = MemoryStorage();
    await launch(tester, storage, chooseSample: false);
    expect(find.text('Plan your dental costs'), findsOneWidget);
    expect(find.text('Privacy policy'), findsOneWidget);
    await tester.tap(find.text('Start a blank workspace'));
    await tester.pumpAndSettle();
    expect(storage.workspace.plans, isEmpty);
    expect(storage.workspace.expenses, isEmpty);
    expect(find.text('Your dental benefits'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('iPhone native tab bar and privacy controls are reachable', (tester) async {
    await launch(tester, MemoryStorage());
    expect(find.byType(CupertinoTabBar), findsOneWidget);
    await tester.tap(find.text('More'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Privacy & data'));
    await tester.tap(find.text('Privacy & data'));
    await tester.pumpAndSettle();
    expect(find.text('Open privacy policy'), findsOneWidget);
    expect(find.textContaining('browser local storage'), findsOneWidget);
    expect(find.textContaining('clear this website’s browser data'), findsOneWidget);
    expect(tester.takeException(), isNull);
  }, variant: TargetPlatformVariant({TargetPlatform.iOS}));

  testWidgets('Fictional dashboard displays expected household balance', (tester) async {
    await launch(tester, MemoryStorage());
    expect(find.text('Your dental benefits'), findsOneWidget);
    expect(find.text(r'$2,305.00'), findsOneWidget);
    expect(find.text(r'$1,195.00 used'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('All destinations open on a narrow mobile screen', (tester) async {
    await launch(tester, MemoryStorage(), size: const Size(360, 800));
    for (final entry in {'Benefits': 'My benefits', 'Estimate': 'Cost estimator', 'Expenses': 'Dental expenses', 'More': 'More', 'Home': 'Your dental benefits'}.entries) {
      await tab(tester, entry.key);
      expect(find.text(entry.value), findsWidgets);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('Manual sample estimate works without a saved plan', (tester) async {
    final storage=MemoryStorage()..value=jsonEncode(Workspace.empty().toJson());
    await launch(tester,storage);
    await tab(tester,'Estimate');
    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Manual sample balance').last);
    await tester.pumpAndSettle();
    await fill(tester,'Quoted cost (CAD)','1000');
    await fill(tester,'Eligible fee (CAD)','1000');
    await fill(tester,'Manual sample balance (CAD)','300');
    await tester.scrollUntilVisible(find.text('Estimated out-of-pocket'),220,scrollable:find.byType(Scrollable).first);
    expect(find.text(r'$700.00'),findsOneWidget);
    expect(storage.workspace.plans,isEmpty);
    expect(tester.takeException(),isNull);
  });
  testWidgets('Estimator blocks expired recorded balances', (tester) async {
    final storage=MemoryStorage();
    final workspace=Workspace.demo(now:DateTime(2020,1,1));
    storage.value=jsonEncode(workspace.toJson());
    await launch(tester,storage);
    await tab(tester,'Estimate');
    await tester.scrollUntilVisible(find.text('Confirm the benefit period'),220,scrollable:find.byType(Scrollable).first);
    expect(find.text('Estimated out-of-pocket'),findsNothing);
    await tester.scrollUntilVisible(find.text('Review benefit plan'),180,scrollable:find.byType(Scrollable).first);
    await tester.tap(find.text('Review benefit plan'));
    await tester.pumpAndSettle();
    expect(find.text('My benefits'),findsOneWidget);
    expect(tester.takeException(),isNull);
  });
  test('decimal numeric input rejects malformed or overly precise values', () {
    for(final value in ['1e3','1,00','0.001','NaN','-1']) {
      expect(validMoney(value),isFalse);
    }
    expect(validMoney('1,000.50'),isTrue);
    expect(parsed('1,000.50'),1000.5);
    expect(displayRate(79.5),'79.5');
    expect(displayRate(80),'80');
  });
  testWidgets('Estimator updates the visible payment and out-of-pocket amount', (tester) async {
    await launch(tester, MemoryStorage());
    await tab(tester, 'Estimate');
    await fill(tester, 'Quoted cost (CAD)', '1000');
    await fill(tester, 'Eligible fee (CAD)', '800');
    await fill(tester, 'Remaining deductible (CAD)', '50');
    await tester.scrollUntilVisible(find.text('Estimated out-of-pocket'), 220, scrollable:find.byType(Scrollable).first);
    expect(find.text(r'$400.00'), findsOneWidget);
    expect(find.text(r'$600.00'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Clear and reset preserve local state and require confirmation', (tester) async {
    final storage = MemoryStorage();
    await launch(tester, storage);
    await tab(tester, 'More');
    await tester.tap(find.text('Settings & demo data'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Clear all sample data'));
    await tester.tap(find.text('Clear all sample data'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(storage.workspace.left, 2305);
    await tester.tap(find.text('Clear all sample data'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Confirm'));
    await tester.pumpAndSettle();
    expect(storage.workspace.plans, isEmpty);
    await tester.tap(find.text('Reset demo data'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Confirm'));
    await tester.pumpAndSettle();
    expect(storage.workspace.left, 2305);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Stored fictional workspace survives a fresh app launch', (tester) async {
    final storage = MemoryStorage();
    final workspace = Workspace.demo();
    workspace.expenses.add(Expense(id: 'test', planId: 'p1', service: 'Fictional cleaning', date: dateKey(DateTime.now()), invoice: 100, paid: 80));
    storage.value = jsonEncode(workspace.toJson());
    await launch(tester, storage);
    expect(find.text(r'$2,225.00'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Appointments can be completed and persisted', (tester) async {
    final storage = MemoryStorage();
    await launch(tester, storage);
    await tab(tester, 'More');
    await tester.tap(find.text('Appointments'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mark done'));
    await tester.pumpAndSettle();
    expect(storage.workspace.appointments.single.done, isTrue);
    expect(find.text('Undo'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  testWidgets('Expense form rejects overpayment then saves a valid fictional expense', (tester) async {
    final storage = MemoryStorage();
    await launch(tester, storage);
    await tab(tester, 'Expenses');
    expect(find.text('Logged insurer payments'), findsOneWidget);
    expect(find.textContaining('Starting plan usage is shown in Benefits'), findsOneWidget);
    await tester.tap(find.text('Add expense'));
    await tester.pumpAndSettle();
    await fill(tester, 'Sample service label', 'Fictional cleaning');
    await fill(tester, 'Invoice (CAD)', '100');
    await fill(tester, 'Insurer actually paid (CAD)', '101');
    await tester.ensureVisible(find.text('Save'));
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Payment cannot exceed the invoice.'), findsOneWidget);
    expect(storage.workspace.left, 2305);
    await fill(tester, 'Insurer actually paid (CAD)', '1');
    expect(find.text('Payment cannot exceed the invoice.'), findsNothing);
    await fill(tester, 'Insurer actually paid (CAD)', '11');
    expect(find.text('Payment cannot exceed the invoice.'), findsNothing);
    await fill(tester, 'Insurer actually paid (CAD)', '110');
    expect(find.text('Payment cannot exceed the invoice.'), findsOneWidget);
    await fill(tester, 'Insurer actually paid (CAD)', '80');
    expect(find.text('Payment cannot exceed the invoice.'), findsNothing);
    await tester.ensureVisible(find.text('Save'));
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(storage.workspace.left, 2225);
    expect(storage.workspace.expenses.any((e) => e.service == 'Fictional cleaning'), isTrue);
    expect(tester.takeException(), isNull);
  });
}
