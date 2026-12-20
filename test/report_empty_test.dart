import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:kneerehab/core/state/app_state.dart';
import 'package:kneerehab/core/theme/app_theme.dart';
import 'package:kneerehab/data/app_spec.dart';
import 'package:kneerehab/features/report/report_page.dart';

/// The report on a phone that has never logged anything has to say so.
///
/// It used to draw the two header lines of a text dump and nothing else: a card
/// with "entries: 0" in it and a blank screen under it, which is the first thing
/// a new user sees on that screen.
void main() {
  testWidgets('an empty report explains itself in both languages', (tester) async {
    for (final lang in ['en', 'ar']) {
      SharedPreferences.setMockInitialValues({
        'onboarded': true,
        'locale': lang,
        'flags': '{}',
        'steps': <String>[],
      });
      final state = AppState();
      await state.load();
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(MaterialApp(
        theme: buildTheme(spec),
        locale: Locale(lang),
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        supportedLocales: const [Locale('en'), Locale('ar')],
        home: ReportPage(state: state),
      ));
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.textContaining(lang == 'ar' ? 'لا تسجيلات بعد' : 'Nothing recorded yet'),
          findsOneWidget,
          reason: 'the empty report does not explain itself in $lang');
      // Nothing to share yet, so no share button offering to share nothing.
      expect(find.byType(FilledButton), findsNothing);
      await tester.pumpWidget(const SizedBox.shrink());
    }
  });
}
