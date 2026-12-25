// Store-art captures, not regression goldens.
//
// Every frame is this app's own widget tree drawn at phone size and written
// straight to PNG through RepaintBoundary.toImage. Nothing is compared by the
// suite, so a plain `flutter test` writes nothing: the captures are rebuilt on
// purpose only.
//
//   flutter test --dart-define=CAPTURE_MODE=true test/store_shots_test.dart
//
// One test per language. The image call runs inside tester.runAsync, because a
// toImage taken on the test's own clock deadlocks the raster thread while an
// animation is on screen, and the suite then looks like a hang. Data is seeded
// through the same prefs keys the app reads - entries, steps, the programme
// start date - so the frames show a real recovery rather than the app's own
// worked example.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:clock/clock.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:kneerehab/core/state/app_state.dart';
import 'package:kneerehab/core/theme/app_theme.dart';
import 'package:kneerehab/core/widgets/widgets.dart';
import 'package:kneerehab/data/app_spec.dart';
import 'package:kneerehab/features/about/about_page.dart';
import 'package:kneerehab/features/clinic/clinic_sheet_page.dart';
import 'package:kneerehab/features/guide/guide_page.dart';
import 'package:kneerehab/features/home/home_page.dart';
import 'package:kneerehab/features/log/log_page.dart';
import 'package:kneerehab/features/program/program_page.dart';
import 'package:kneerehab/features/report/report_page.dart';

/// The instant every frame is drawn at: the day the set was shot. These screens
/// print dates and countdowns, so a capture taken on the wall clock asserts that
/// day - a countdown moves a day per day and the frame goes red with no commit
/// to blame. The harness pins the clock here; lib/ reads it through clock.now().
final DateTime kShotAt = DateTime.utc(2026, 12, 21, 9, 30);

/// A capture test with the clock frozen at [kShotAt] for the whole body, so
/// every date on every frame comes from the pin and not from the runner.
void shotTest(String description, Future<void> Function(WidgetTester tester) body,
    {Timeout? timeout}) {
  testWidgets(description,
      (tester) => withClock(Clock.fixed(kShotAt), () => body(tester)),
      timeout: timeout);
}

const bool _captureMode = bool.fromEnvironment('CAPTURE_MODE');
String? _skipReason;
String captureDir() => 'store/captures';

/// Sixteen days of a knee recovery, counting back from today: the pain after
/// each session settles from six to two, the swelling comes down with it, the
/// walking goes from ten minutes to thirty-five, and the bend opens from 70 to
/// 105 degrees. The last two sessions are inside the app's tolerable range, so
/// the programme card has a real decision to show and a real number to name.
/// Notes sit on the two days the pain rose, which is what a person writes.
/// The canvas a shot is drawn on. The iPad slot is 2064 x 2752, so a tablet
/// capture is laid out at 1032 x 1376 logical and every tablet shot uses that
/// canvas whatever height its phone variant asks for: a 2064 x 1688 capture - the
/// phone's 844 dp at tablet width - is a landscape shape and lands in the portrait
/// card as a small window with the gradient showing under it. A page that needs
/// more rows than 1376 on a phone gets them back from the tablet's own width.
Size shotCanvas(({String suffix, double width, double ratio}) layout, double heightDp) {
  final h = layout.suffix == '_tablet'
      ? 1376.0
      : layout.suffix == '_play'
          ? 640.0
          : heightDp;
  return Size(layout.width * layout.ratio, h * layout.ratio);
}

List<Map<String, Object?>> _entries(String lang) {
  final today = clock.now();
  const before = [6, 6, 5, 5, 5, 4, 4, 4, 3, 3, 4, 3, 3, 2, 2, 2];
  const after = [5, 5, 4, 4, 4, 3, 3, 3, 2, 2, 3, 2, 2, 2, 2, 2];
  const swelling = [4, 4, 3, 3, 3, 3, 2, 2, 2, 2, 3, 2, 2, 1, 1, 1];
  const walk = [10, 12, 12, 15, 15, 18, 18, 20, 22, 22, 20, 25, 25, 30, 32, 35];
  const bend = [70, 72, 75, 78, 80, 82, 85, 88, 90, 92, 90, 95, 98, 100, 102, 105];
  final notesEn = {
    5: 'Stairs at home, then the swelling came up.',
    10: 'Walked further than the plan said.',
  };
  final notesAr = {
    5: 'الدرج في البيت ثم ارتفع التورم.',
    10: 'مشيت أكثر مما تقول الخطة.',
  };
  final notes = lang == 'ar' ? notesAr : notesEn;
  return List<Map<String, Object?>>.generate(before.length, (i) {
    final date = DateTime(today.year, today.month, today.day)
        .subtract(Duration(days: before.length - 1 - i));
    return {
      'date': date.toIso8601String(),
      'values': {
        'pain_before': before[i],
        'pain_after': after[i],
        'swelling': swelling[i],
        'walk': walk[i],
        'bend': bend[i],
      },
      'note': notes[i] ?? '',
    };
  });
}

Future<void> _loadFonts() async {
  final root = Platform.environment['FLUTTER_ROOT'];
  if (root == null || root.isEmpty) {
    throw StateError('FLUTTER_ROOT is not set: the capture needs the SDK fonts');
  }
  final material = Directory('$root/bin/cache/artifacts/material_fonts');

  // Every family is required. A missing one draws boxes, or the wrong
  // letterforms, in a frame that still passes - and the frames are the product.
  Future<void> load(String family, File file) async {
    if (!file.existsSync()) {
      throw StateError('$family font not found at ${file.path}');
    }
    final loader = FontLoader(family)
      ..addFont(Future.value(file.readAsBytesSync().buffer.asByteData()));
    await loader.load();
  }

  // The app ships no fonts: Latin comes from the SDK's Roboto, and the Arabic
  // faces are vendored under test/fonts as OFL fixtures. This used to read them
  // out of a neighbouring app's assets, which worked on exactly one machine and
  // drew blocks everywhere else without saying so. That is a capture
  // environment fix, not something the app carries.
  for (final weight in const ['Regular', 'Medium', 'Bold']) {
    await load('Roboto', File('${material.path}/Roboto-$weight.ttf'));
  }
  await load('MaterialIcons', File('${material.path}/MaterialIcons-Regular.otf'));
  await load('Noto Sans', File('test/fonts/NotoSans-Regular.ttf'));
  final almarai = File('test/fonts/Almarai-Regular.ttf');
  await load('Almarai', almarai);
  // The theme names 'Noto Sans Arabic' and 'Noto Naskh Arabic' as its own
  // fallbacks, so a widget styled from the theme asks for those families by
  // name. Registering them against the same file keeps a themed label from
  // drawing as boxes while the rest of the page reads fine.
  await load('Noto Sans Arabic', almarai);
  await load('Noto Naskh Arabic', almarai);
}

/// The programme start is five weeks back, so the week card names a week the
/// person is actually in rather than week one, and the progress bar has moved.
String _startDate() {
  final today = clock.now();
  return DateTime(today.year, today.month, today.day)
      .subtract(const Duration(days: 35))
      .toIso8601String();
}

/// Every step of weeks one and two, and two of week three's three: a recovery
/// that is going well and is not finished, which is the state the frames want.
List<String> _doneSteps() => [
      for (var s = 0; s < spec.weeks[0].steps.length; s++) 'w0s$s',
      for (var s = 0; s < spec.weeks[1].steps.length; s++) 'w1s$s',
      'w2s0',
      'w2s1',
    ];

Future<AppState> _boot(String lang) async {
  SharedPreferences.setMockInitialValues({
    'locale': lang,
    'onboarded': true,
    'example_cleared': true,
    'entries': jsonEncode(_entries(lang)),
    'steps': _doneSteps(),
    'flags': jsonEncode({'programme_start': _startDate()}),
  });
  final state = AppState();
  await state.load();
  return state;
}

void main() {
  setUpAll(() async {
    if (!_captureMode) {
      _skipReason = 'capture run only: --dart-define=CAPTURE_MODE=true';
      return;
    }
    Directory(captureDir()).createSync(recursive: true);
    await _loadFonts();
  });

  // Two surfaces. The iPad frame needs a capture laid out at tablet width: a phone
  // capture scaled up is a different composition, not a bigger one. The width
  // changes between the two, the logical heights do not - a page that needed 1900 dp
  // on a phone needs less on a tablet, but it still needs its tall variant.
  // Three surfaces. The Play frames were composed from the Apple captures at the
  // Play canvas, so a 9:16 frame showed a 6.7-inch layout squeezed into it - a
  // screen a Play buyer never sees. Play's phone is 360 x 640 logical at 3x, which
  // is 1080 x 1920.
  const layouts = [
    (suffix: '', width: 390.0, ratio: 3.0),
    (suffix: '_tablet', width: 1032.0, ratio: 2.0),
    (suffix: '_play', width: 360.0, ratio: 3.0),
  ];
  for (final layout in layouts) {
  for (final arabic in [false, true]) {
    // The language the app is asked for, and the prefix its files carry. They are
    // not the same string: 'ar_tablet' is not a locale, and seeding the app with it
    // drew an English screen inside an RTL layout.
    final code = arabic ? 'ar' : 'en';
    final lang = code + layout.suffix;
    shotTest('capture $lang', (tester) async {
      if (_skipReason != null) {
        markTestSkipped(_skipReason!);
        return;
      }
      // flutter_test paints every shadow as a solid black shape, which turns a
      // raised card into a black ring. The flag is read at paint time.
      debugDisableShadows = false;
      addTearDown(() => debugDisableShadows = true);

      tester.view.physicalSize =
          shotCanvas(layout, 844);
      tester.view.devicePixelRatio = layout.ratio;
      addTearDown(tester.view.reset);

      final state = await _boot(code);
      final key = GlobalKey();

      void drain() {
        for (Object? e = tester.takeException();
            e != null;
            e = tester.takeException()) {
          debugPrint('drawn with: $e');
        }
      }

      Future<void> shot(String name) async {
        await tester.pump(const Duration(milliseconds: 400));
        drain();
        final boundary =
            key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        await tester.runAsync(() async {
          final image = await boundary.toImage(pixelRatio: layout.ratio);
          final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
          File('${captureDir()}/${lang}_$name.png')
              .writeAsBytesSync(bytes!.buffer.asUint8List());
          image.dispose();
        });
      }

      Future<void> pumpPage(Widget page) async {
        final theme = buildTheme(spec);
        await tester.pumpWidget(
          RepaintBoundary(
            key: key,
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: theme.copyWith(
                textTheme: theme.textTheme.apply(
                  fontFamilyFallback: const ['Roboto', 'Noto Sans', 'Almarai'],
                ),
              ),
              locale: Locale(code),
              supportedLocales: const [Locale('en'), Locale('ar')],
              localizationsDelegates: GlobalMaterialLocalizations.delegates,
              builder: (context, child) => Directionality(
                textDirection: arabic ? TextDirection.rtl : TextDirection.ltr,
                child: child ?? const SizedBox.shrink(),
              ),
              home: page,
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 300));
        drain();
      }

      await pumpPage(HomePage(state: state));
      await shot('home');

      // The form opens at the floor of every scale, and a form of zeroes is a
      // half-empty screen. Values are seeded through each field's own callback,
      // never by tapping a position: a slider mirrors in RTL, so a tap at 60%
      // of its width is one number in English and a different one in Arabic,
      // and the frame then shows a record nobody entered. Each seeded value is
      // asserted back off the widget, so a mirrored or reordered field fails
      // the run instead of reaching a screenshot.
      Future<void> fillForm(int painBefore, int painAfter, int swelling,
          int walk, int bend) async {
        final sliders = find.byType(Slider);
        final targets = <int>[painBefore, painAfter, swelling];
        for (var i = 0; i < targets.length && i < sliders.evaluate().length; i++) {
          tester.widget<Slider>(sliders.at(i)).onChanged!(targets[i].toDouble());
          await tester.pump();
        }
        for (var i = 0; i < targets.length && i < sliders.evaluate().length; i++) {
          expect(tester.widget<Slider>(sliders.at(i)).value, targets[i].toDouble(),
              reason: 'slider $i holds the value it was seeded with');
        }
        final numbers = find.byType(TextFormField);
        await tester.enterText(numbers.at(0), '$walk');
        await tester.pump();
        await tester.enterText(numbers.at(1), '$bend');
        await tester.pump();
        await tester.enterText(numbers.at(2),
            arabic ? 'الدرج كان الأصعب اليوم.' : 'The stairs were the hardest part.');
        await tester.pump(const Duration(milliseconds: 300));
        drain();
      }

      await pumpPage(LogPage(state: state));
      await fillForm(3, 2, 1, 35, 105);
      await shot('log');

      // The history under the form is the part that shows the app doing its
      // job, so a second frame carries it rather than a form of zeroes.
      await tester.drag(find.byType(ListView).first, const Offset(0, -560));
      await tester.pump(const Duration(milliseconds: 500));
      drain();
      await shot('log_b');

      await pumpPage(ProgramPage(state: state));
      await shot('program');

      // The week cards under the plan: the steps a person ticks, and the
      // progression decision that reads the pain they logged.
      await tester.drag(find.byType(ListView).first, const Offset(0, -700));
      await tester.pump(const Duration(milliseconds: 500));
      drain();
      await shot('program_b');

      await pumpPage(GuidePage(state: state));
      await shot('guide');

      await pumpPage(SectionPage(section: spec.sections.first, state: state));
      await shot('section');

      // The first item opened, so the frame shows the guidance itself - the
      // body and the source under it - rather than a list of collapsed titles.
      await tester.tap(find.byType(ItemCard).first);
      await tester.pump(const Duration(milliseconds: 400));
      drain();
      await shot('section_open');

      await pumpPage(ReportPage(state: state));
      await shot('report');
      // At 844 dp the report's cards and the list that follows them have no
      // blank band wide enough for a cut, so a crop can only end inside the
      // list. On a taller surface the whole page lays out in one image and the
      // paper under the last card is there to cut in.
      tester.view.physicalSize =
          shotCanvas(layout, 1100);
      await pumpPage(ReportPage(state: state));
      await shot('report_tall');
      tester.view.physicalSize =
          shotCanvas(layout, 844);

      // The report's cards and the questions after them have no blank band
      // between them at 844 dp, so a crop can only end inside the list. On a
      // surface tall enough for the whole page to lay out, the paper under the
      // last card is there to cut in.
      tester.view.physicalSize =
          shotCanvas(layout, 1900);
      await pumpPage(ReportPage(state: state));
      await shot('report_xxl');
      tester.view.physicalSize =
          shotCanvas(layout, 844);

      await pumpPage(ClinicSheetPage(state: state));
      await shot('clinic');

      await pumpPage(AboutPage(state: state));
      await shot('about');

      // The Play canvas is 640 dp tall and the about page runs past it: the
      // sources block sits below the fold, and the capture taken at the top of
      // the page stopped inside its first URL. A second capture, scrolled to the
      // end of the page, holds the block and the paper over it. Shot in every
      // layout so the same name exists for all three, but only the Play frames
      // are cut from it.
      // Four separate drags, not one long one: a single gesture of a few
      // thousand dp stops short of the end of the scroll (measured: 28 dp of the
      // page's own bottom padding stayed below the edge), and the frame then
      // ends flush against the last URL. Each drag settles before the next.
      for (var i = 0; i < 4; i++) {
        await tester.drag(find.byType(ListView).first, const Offset(0, -700));
        await tester.pump(const Duration(milliseconds: 400));
      }
      drain();
      await shot('about_sources');

      // The home screen's lower half: the signature exercises, the progress
      // card and the quick actions under them.
      await pumpPage(HomePage(state: state));
      await tester.drag(find.byType(ListView).first, const Offset(0, -640));
      await tester.pump(const Duration(milliseconds: 500));
      drain();
      await shot('home_b');

      // The exercise player, opened the way a person opens it: the play button
      // on the first exercise of today's set. Captured last, because the screen
      // pushes its own route and holds a running timer.
      await pumpPage(HomePage(state: state));
      // The exercise rows sit below the fold, and a ListView does not build
      // what is off screen, so the section has to be scrolled to first.
      await tester.drag(find.byType(ListView).first, const Offset(0, -640));
      await tester.pump(const Duration(milliseconds: 500));
      drain();
      final play = find.byIcon(Icons.play_circle_outline);
      if (play.evaluate().isNotEmpty) {
        await tester.tap(play.first);
        await tester.pumpAndSettle();
        await tester.pump(const Duration(seconds: 2));
        drain();
        await shot('session');
      }
    });
  }
  }
}
