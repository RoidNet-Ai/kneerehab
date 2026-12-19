import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:kneerehab/core/l10n/digits.dart';
import 'package:kneerehab/core/monetize/billing.dart';
import 'package:kneerehab/core/state/app_state.dart';
import 'package:kneerehab/core/theme/app_theme.dart';
import 'package:kneerehab/data/app_spec.dart';
import 'package:kneerehab/features/clinic/clinic_sheet_page.dart';
import 'package:kneerehab/features/home/home_page.dart';
import 'package:kneerehab/features/log/log_page.dart';
import 'package:kneerehab/features/program/program_page.dart';

Widget _host(Widget page, String lang) => MaterialApp(
      theme: buildTheme(spec),
      home: MediaQuery(
        data: const MediaQueryData(size: Size(390, 844)),
        child: Directionality(
          textDirection: lang == 'ar' ? TextDirection.rtl : TextDirection.ltr,
          child: page,
        ),
      ),
    );

Future<AppState> _state(String lang) async {
  SharedPreferences.setMockInitialValues({
    'onboarded': true,
    'locale': lang,
    'flags': '{}',
    'steps': <String>[],
    'entries':
        '[{"date":"2026-12-19T18:40:00.000","values":{"pain_before":6,"pain_after":5,"swelling":5,"walk":40,"bend":95},"note":"Stairs were hard."}]',
  });
  final state = AppState();
  await state.load();
  return state;
}

void main() {
  for (final lang in ['en', 'ar']) {
    testWidgets('the programme does not print the week twice ($lang)',
        (tester) async {
      final state = await _state(lang);
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(_host(ProgramPage(state: state), lang));
      await tester.pumpAndSettle();

      final texts = tester
          .widgetList<Text>(find.byType(Text))
          .map((widget) => widget.data ?? '');
      for (final text in texts) {
        final weeks = RegExp(lang == 'ar' ? r'الأسبوع' : r'\bWeek\b')
            .allMatches(text)
            .length;
        expect(weeks, lessThan(2), reason: 'the week is printed twice: $text');
      }
      // The week's own title still names it, which is what the label used to
      // do - once, not twice.
      expect(find.text(spec.weeks.first.title(lang)), findsOneWidget);
    });

    testWidgets('the recovery record is a table with written dates ($lang)',
        (tester) async {
      final state = await _state(lang);
      Billing.isPro.value = true;
      addTearDown(() => Billing.isPro.value = false);
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(_host(ClinicSheetPage(state: state), lang));
      await tester.pumpAndSettle();

      // A header row and a row per entry, with the date written out in the
      // table's column and the prepared date written out in full above it.
      expect(find.text(shortDate(DateTime(2026, 12, 19), lang)), findsOneWidget);
      expect(
        find.textContaining(readableDate(DateTime.now(), lang)),
        findsWidgets,
      );
      final iso = RegExp(r'\d{4}-\d{2}-\d{2}');
      final texts = tester
          .widgetList<Text>(find.byType(Text))
          .map((widget) => widget.data ?? '');
      expect(texts.where(iso.hasMatch), isEmpty);
      // The old dump joined fields with " | " and headed itself "entries: N".
      expect(texts.where((text) => text.contains(' | ')), isEmpty);
      // Column headings, not field sentences: the table has a header row.
      expect(find.text(lang == 'ar' ? 'قبل' : 'Before'), findsOneWidget);
      expect(find.text(lang == 'ar' ? 'بعد' : 'After'), findsOneWidget);
    });

    testWidgets('history dates are written out and delete is behind the menu ($lang)',
        (tester) async {
      final state = await _state(lang);
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(_host(LogPage(state: state), lang));
      await tester.pumpAndSettle();

      // The form is above the history, so the row has to be scrolled to.
      await tester.scrollUntilVisible(
        find.text(readableDate(DateTime(2026, 12, 19), lang)),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(find.text(readableDate(DateTime(2026, 12, 19), lang)), findsOneWidget);
      expect(find.text(lang == 'ar' ? 'حذف' : 'Delete'), findsNothing);

      await tester.tap(find.byIcon(Icons.more_vert));
      await tester.pumpAndSettle();
      await tester.tap(find.text(lang == 'ar' ? 'حذف' : 'Delete'));
      await tester.pumpAndSettle();
      expect(state.entries, isEmpty);

      await tester.tap(find.text(lang == 'ar' ? 'تراجع' : 'Undo'));
      await tester.pumpAndSettle();
      expect(state.entries, hasLength(1));
    });
  }

  testWidgets('the exercise row keeps a gap before the play glyph', (tester) async {
    final state = await _state('en');
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_host(HomePage(state: state), 'en'));
    await tester.pumpAndSettle();

    final icons = find.byIcon(Icons.play_circle_outline);
    expect(icons, findsWidgets);
    final iconRect = tester.getRect(icons.first);
    // The frequency is the text immediately to its left; it used to touch.
    final texts = find.byType(Text);
    var nearest = 0.0;
    for (final element in texts.evaluate()) {
      final box = element.renderObject! as RenderBox;
      if (box.size.isEmpty) continue;
      final rect = box.localToGlobal(Offset.zero) & box.size;
      if ((rect.center.dy - iconRect.center.dy).abs() > 12) continue;
      final gap = iconRect.left - rect.right;
      if (gap >= 0 && (nearest == 0.0 || gap < nearest)) nearest = gap;
    }
    expect(nearest, greaterThanOrEqualTo(8),
        reason: 'the play glyph is jammed against the text');
  });

  testWidgets('a rehab app has no foods screen in its navigation', (tester) async {
    final state = await _state('en');
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_host(HomePage(state: state), 'en'));
    await tester.pumpAndSettle();

    // The plan carries no foods, so the screen that listed them was empty:
    // "0 foods", an empty plate and "Nothing found". It is not in the app now.
    expect(find.byIcon(Icons.local_dining_outlined), findsNothing);
    expect(find.text(spec.foodTitle('en')), findsNothing);
  });
}
