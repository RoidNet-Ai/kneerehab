// The Arabic about page has to name the body it cites, on the screen.
//
// sourceLabel() returns a source's labelAr when the language is Arabic, and the
// about page prints that string under the URL. A test that reads app_spec.dart
// and finds the Arabic name proves only that the data carries it; the defect it
// guards against is a screen that prints the English title in the middle of an
// Arabic page, which is a thing you can only see once the page is built.
//
// So: render the page in Arabic, assert the Arabic name is on it, and keep a
// golden of the whole page, because the assertion proves today and the golden
// proves the next person.
//
//   flutter test test/about_arabic_source_test.dart            (assert only)
//   flutter test test/about_arabic_source_test.dart --update-goldens
//
// The fonts are loaded for real and a missing one fails the run. The test
// renderer draws every glyph as a solid block unless a font is registered, and
// a capture that skips a font it cannot find stays green while the frame shows
// boxes - so the skip is a throw here, not a return.
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:kneerehab/core/state/app_state.dart';
import 'package:kneerehab/core/theme/app_theme.dart';
import 'package:kneerehab/data/app_spec.dart';
import 'package:kneerehab/features/about/about_page.dart';

/// The Arabic name the spec carries for the West Suffolk leaflet.
const String westSuffolkAr = 'مستشفى وست سوفولك: نصائح بعد استبدال الركبة';

Future<void> _loadFonts() async {
  final root = Platform.environment['FLUTTER_ROOT'];
  if (root == null) {
    throw StateError('FLUTTER_ROOT is not set: run this through flutter test');
  }
  final material = Directory('$root/bin/cache/artifacts/material_fonts');

  Future<void> load(String family, File file) async {
    if (!file.existsSync()) {
      throw StateError('font for $family not found at ${file.path}');
    }
    final loader = FontLoader(family)
      ..addFont(Future.value(file.readAsBytesSync().buffer.asByteData()));
    await loader.load();
  }

  // Latin and icons come from the SDK running the test; Arabic comes from the
  // copy committed beside this test, because the app ships no font of its own
  // and the theme asks for it by name in fontFamilyFallback.
  for (final weight in const ['Regular', 'Medium', 'Bold']) {
    await load('Roboto', File('${material.path}/Roboto-$weight.ttf'));
  }
  await load('MaterialIcons', File('${material.path}/MaterialIcons-Regular.otf'));
  await load('Noto Sans Arabic', File('test/fonts/Almarai-Regular.ttf'));
}

Future<AppState> _arabicState() async {
  SharedPreferences.setMockInitialValues({
    'onboarded': true,
    'locale': 'ar',
    'flags': '{}',
    'steps': <String>[],
  });
  final state = AppState();
  await state.load();
  return state;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('the Arabic about page names the source in Arabic', (tester) async {
    await _loadFonts();
    final state = await _arabicState();

    // Tall enough that the sources list is on screen without a scroll: a
    // golden of a scrolled ListView is a golden of a scroll offset.
    tester.view.physicalSize = const Size(390, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: buildTheme(spec),
      locale: const Locale('ar'),
      supportedLocales: const [Locale('en'), Locale('ar')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: AboutPage(state: state),
    ));
    await tester.pumpAndSettle();

    // The claim: the Arabic name is on the screen, not only in the data.
    expect(find.textContaining(westSuffolkAr), findsOneWidget,
        reason: 'the Arabic about page printed no Arabic name for the West '
            'Suffolk leaflet');
    // And the English title it replaces is not sitting in the middle of it.
    expect(
        find.textContaining(
            'West Suffolk Hospital NHS: advice following total knee replacement'),
        findsNothing,
        reason: 'the English source title is on the Arabic page');

    await expectLater(find.byType(AboutPage),
        matchesGoldenFile('goldens/about_ar.png'));
  });
}
