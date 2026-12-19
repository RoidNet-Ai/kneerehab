// Store-art captures, not regression goldens.
//
// These frames feed store/screenshots/tools/render.py. Every frame is the app's
// own widget tree drawn at phone size and written straight to PNG: nothing is
// compared by the suite, nothing is painted into the image.
//
//   flutter test test/store_shots_test.dart
//
// The record is seeded through the same prefs keys the app reads, so the
// programme carries weeks already behind the person and the log carries two
// weeks of real sessions. The fonts come from store/fonts, because this app
// ships no font assets and a widget test draws Arabic as empty boxes without
// them: the theme asks for Roboto in Latin and for Noto Sans Arabic and Noto
// Naskh Arabic in Arabic, so those are the names the faces are loaded under.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:kneerehab/app.dart';
import 'package:kneerehab/core/state/app_state.dart';
import 'package:kneerehab/core/theme/app_theme.dart';
import 'package:kneerehab/data/app_spec.dart';
import 'package:kneerehab/features/guide/guide_page.dart';
import 'package:kneerehab/features/log/log_page.dart';
import 'package:kneerehab/features/program/program_page.dart';
import 'package:kneerehab/features/report/report_page.dart';

/// A fixed today, so the frames say the same dates whenever they are shot.
final _today = DateTime(2026, 12, 20);

// Two weeks of a real recovery: pain falling, swelling settling, walking
// getting longer, the knee bending further. Flat numbers would make the report
// say nothing.
const _painBefore = [6, 6, 5, 5, 4, 4, 4, 3, 3, 3, 3, 2, 2, 2];
const _painAfter = [5, 5, 4, 4, 3, 3, 3, 3, 2, 2, 2, 2, 1, 1];
const _swelling = [5, 5, 4, 4, 3, 3, 3, 2, 2, 2, 1, 1, 1, 1];
const _walk = [40, 45, 50, 60, 60, 70, 80, 90, 100, 110, 120, 130, 140, 150];
const _bend = [70, 72, 75, 78, 80, 82, 85, 88, 90, 95, 98, 100, 105, 110];

List<Map<String, Object?>> _entries() {
  return List<Map<String, Object?>>.generate(14, (i) {
    final day = _today.subtract(Duration(days: i));
    return {
      'date': DateTime(day.year, day.month, day.day, 9).toIso8601String(),
      'values': {
        'pain_before': _painBefore[i],
        'pain_after': _painAfter[i],
        'swelling': _swelling[i],
        'walk': _walk[i],
        'bend': _bend[i],
      },
      'note': '',
    };
  });
}

String captureDir() {
  var d = Directory.current;
  for (var i = 0; i < 4; i++) {
    if (Directory('${d.path}/store').existsSync()) return '${d.path}/store/captures';
    d = d.parent;
  }
  return 'store/captures';
}

Future<ByteData> _fontBytes(String name) async {
  final bytes = await File('store/fonts/$name').readAsBytes();
  return ByteData.view(Uint8List.fromList(bytes).buffer);
}

Future<void> _loadFonts() async {
  // The theme sets no Latin family, so Latin falls to Roboto, and it asks for
  // ['Noto Sans Arabic', 'Noto Naskh Arabic'] in Arabic. A widget test has
  // none of those, so each name is loaded here, from store/fonts. Loading a
  // face under its own name instead is silently useless: the theme keeps
  // asking for the name it set, and every glyph comes out as a box.
  final latin = FontLoader('Roboto')
    ..addFont(_fontBytes('NotoSans-Regular.ttf'))
    ..addFont(_fontBytes('NotoSans-Bold.ttf'));
  await latin.load();
  final arabic = FontLoader('Noto Sans Arabic')
    ..addFont(_fontBytes('Almarai-Regular.ttf'))
    ..addFont(_fontBytes('Almarai-Bold.ttf'))
    ..addFont(_fontBytes('Almarai-ExtraBold.ttf'));
  await arabic.load();
  final naskh = FontLoader('Noto Naskh Arabic')
    ..addFont(_fontBytes('Almarai-Regular.ttf'))
    ..addFont(_fontBytes('Almarai-Bold.ttf'));
  await naskh.load();
  final icons = FontLoader('MaterialIcons')
    ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
  await icons.load();
}

Future<AppState> _boot({required bool arabic}) async {
  SharedPreferences.resetStatic();
  SharedPreferences.setMockInitialValues({
    'locale': arabic ? 'ar' : 'en',
    'entries': jsonEncode(_entries()),
    'steps': _doneSteps(),
    'onboarded': true,
    'example_cleared': true,
  });
  final state = AppState();
  await state.load();
  return state;
}

/// Five weeks behind the person and the sixth begun: the programme screen has
/// finished, current and waiting weeks on it, and the home screen has a real
/// progress line rather than a zero.
List<String> _doneSteps() {
  final done = <String>[];
  for (var w = 0; w < spec.weeks.length; w++) {
    for (var s = 0; s < spec.weeks[w].steps.length; s++) {
      if (w < 5 || (w == 5 && s < 2)) done.add('w${w}s$s');
    }
  }
  return done;
}

Future<void> _shoot(WidgetTester tester, GlobalKey key, String name) async {
  final path = '${captureDir()}/$name.png';
  if (File(path).existsSync()) return;
  final boundary = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: 3.0);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    File(path).writeAsBytesSync(bytes!.buffer.asUint8List());
    image.dispose();
  });
}

Widget _wrap(AppState state, Widget page) {
  final arabic = state.lang == 'ar';
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: buildTheme(spec),
    locale: arabic ? const Locale('ar') : const Locale('en'),
    supportedLocales: const [Locale('en'), Locale('ar')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    builder: (context, child) => Directionality(
      textDirection: arabic ? TextDirection.rtl : TextDirection.ltr,
      child: child ?? const SizedBox.shrink(),
    ),
    home: page,
  );
}

Future<void> _pumpPage(
  WidgetTester tester,
  AppState state,
  GlobalKey key,
  Widget page,
) async {
  await tester.pumpWidget(
    RepaintBoundary(key: key, child: _wrap(state, page)),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
}

void main() {
  // The test renderer draws shadows as solid shapes by default, which turns a
  // soft card shadow into a black ring. Draw the real shadow.
  debugDisableShadows = false;

  setUpAll(() async {
    Directory(captureDir()).createSync(recursive: true);
    await _loadFonts();
  });

  // One test, two boots: a second test in the same file hangs on the prefs
  // instance the first one completed.
  testWidgets('capture en and ar frames', (tester) async {
    debugDisableShadows = false;
    addTearDown(() => debugDisableShadows = true);
    tester.view.physicalSize = const Size(1170, 2900);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    for (final arabic in [false, true]) {
      final suffix = arabic ? '_ar' : '';
      final state = await _boot(arabic: arabic);

      // The screen the app opens on: today's exercises, ticked off against the
      // week the person is actually in.
      final homeKey = GlobalKey();
      await tester.pumpWidget(RepaintBoundary(key: homeKey, child: AppRoot(state: state)));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 700));
      await _shoot(tester, homeKey, 'today$suffix');

      // Lower down the same screen: the progress line and the week.
      await tester.drag(find.byType(ListView).first, const Offset(0, -560));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await _shoot(tester, homeKey, 'home_week$suffix');

      // The log's history: what a recovery record is for. The blank form above
      // it is a form waiting to be filled, not a screen that says what the app
      // does.
      final logKey = GlobalKey();
      await _pumpPage(tester, state, logKey, LogPage(state: state));
      await tester.drag(find.byType(ListView).first, const Offset(0, -820));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await _shoot(tester, logKey, 'log$suffix');

      // The staged programme: weeks behind, the week in hand, the ones waiting.
      final programKey = GlobalKey();
      await _pumpPage(tester, state, programKey, ProgramPage(state: state));
      await _shoot(tester, programKey, 'program$suffix');

      // What the record adds up to, in the words the report uses.
      final reportKey = GlobalKey();
      await _pumpPage(tester, state, reportKey, ReportPage(state: state));
      await _shoot(tester, reportKey, 'report$suffix');

      // The guide: the app's own answers, not the paywall sheet. The clinic
      // sheet is the Pro upsell when nothing is bought, and a frame of a
      // paywall is not art.
      final guideKey = GlobalKey();
      await _pumpPage(tester, state, guideKey, GuidePage(state: state));
      await _shoot(tester, guideKey, 'guide$suffix');

      // No food screen: this app's spec carries no foods, so the page renders
      // an empty plate and "Nothing found". Reported, not shot.
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    }
  });
}
