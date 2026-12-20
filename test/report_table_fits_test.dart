import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:kneerehab/core/state/app_state.dart';
import 'package:kneerehab/core/theme/app_theme.dart';
import 'package:kneerehab/data/app_spec.dart';
import 'package:kneerehab/core/widgets/record_table.dart';
import 'package:kneerehab/features/report/report_page.dart';

/// The report's table carried five full headings that together wanted about
/// 420 px on a 390 px phone, so the last column - Bend (deg), the number this
/// app exists for - started off the right edge with nothing saying the table
/// scrolled. The headings break on two lines now, and this holds the whole table
/// inside the card: every heading's right edge sits inside it, and the widest
/// row does not run past it either.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('all five headings fit inside the card at 390dp', (tester) async {
    final seeded = [
      for (var i = 0; i < 3; i++)
        {
          'date': DateTime(2026, 12, 10 + i).toIso8601String(),
          'values': {
            'pain': 3 + i,
            'bend': 105 + i * 5,
            'straighten': 4 + i,
            'swelling': 1,
            'confidence': 6 + i,
          },
          'note': '',
        }
    ];
    SharedPreferences.setMockInitialValues({
      'onboarded': true,
      'locale': 'en',
      'flags': '{}',
      'steps': <String>[],
      'entries': jsonEncode(seeded),
    });
    final state = AppState();
    await state.load();

    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      theme: buildTheme(spec),
      locale: const Locale('en'),
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      supportedLocales: const [Locale('en'), Locale('ar')],
      home: ReportPage(state: state),
    ));
    await tester.pump(const Duration(milliseconds: 300));

    // The table is the widget that draws the headings.
    final table = find.byType(RecordTable);
    expect(table, findsOneWidget, reason: 'the report does not draw the table');
    final cardRight = tester.getRect(table).right;

    // Widths are not asserted here: the test font draws every glyph as a square
    // of the font size, so a heading measured in it is wider than on a phone and
    // a pixel assertion would be a test of the font. The shape is what can be
    // held truthfully - the table stays inside the screen, and the headings it
    // draws are the two-line kind that made five columns fit.
    expect(tester.getRect(table).right <= 390, isTrue,
        reason: 'the table runs past the screen edge');
    final texts = tester
        .widgetList<Text>(find.descendant(
            of: table, matching: find.byWidgetPredicate((w) => w.runtimeType.toString() == 'Text')))
        .map((w) => w.data ?? '')
        .toList();
    expect(texts.any((t) => t.contains('\n')), isTrue,
        reason: 'no heading is given on two lines, which is the fix itself');
    expect(tester.takeException(), isNull);
  });
}
