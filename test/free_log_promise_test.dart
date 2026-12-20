import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:kneerehab/core/l10n/strings.dart';
import 'package:kneerehab/core/monetize/billing.dart';
import 'package:kneerehab/core/state/app_state.dart';
import 'package:kneerehab/features/clinic/clinic_sheet_page.dart';
import 'package:kneerehab/features/log/log_page.dart';

/// The Pro screen tells a person what they keep without paying: "everything you
/// log stays free and stays on this phone", and the appointment sheet is what
/// the purchase opens. That sentence is a promise, and this test is what holds
/// it. The log has to open with nothing bought; the sheet is the screen behind
/// the gate. If a later change puts the log behind `Billing.isPro`, this fails
/// instead of shipping a screen that contradicts the app's own copy.
void main() {
  Future<AppState> state() async {
    SharedPreferences.setMockInitialValues({
      'locale': 'en',
      'onboarded': true,
      'example_cleared': true,
    });
    final s = AppState();
    await s.load();
    return s;
  }

  Future<void> pump(WidgetTester tester, Widget page) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      supportedLocales: const [Locale('en'), Locale('ar')],
      home: page,
    ));
    await tester.pumpAndSettle();
  }

  tearDown(() => Billing.debugSetPro(false));

  testWidgets('the log opens with nothing bought', (tester) async {
    Billing.debugSetPro(false);
    await pump(tester, LogPage(state: await state()));
    expect(find.text(t('add_entry', 'en')), findsOneWidget,
        reason: 'the log is free by promise, not by accident');
    expect(find.text(t('save', 'en')), findsOneWidget);
  });

  testWidgets('the appointment sheet is the screen behind the gate',
      (tester) async {
    Billing.debugSetPro(false);
    await pump(tester, ClinicSheetPage(state: await state()));
    expect(find.text(t('sheet_locked_title', 'en')), findsOneWidget,
        reason: 'the sheet is what Pro opens');
  });

  testWidgets('and it opens once Pro is bought', (tester) async {
    Billing.debugSetPro(true);
    await pump(tester, ClinicSheetPage(state: await state()));
    expect(find.text(t('sheet_locked_title', 'en')), findsNothing);
  });
}
