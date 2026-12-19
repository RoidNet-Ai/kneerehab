import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:kneerehab/features/session/session_player.dart';

const _steps = [
  SessionStep(
    nameEn: 'Ankle pumps',
    nameAr: 'تحريك الكاحل',
    doseEn: '20 reps',
    doseAr: '20 تكرار',
    cueEn: 'Move only the ankle.',
    cueAr: 'حرّك الكاحل فقط.',
    seconds: 3,
  ),
  SessionStep(
    nameEn: 'Heel slides',
    nameAr: 'سحب الكعب',
    doseEn: '10 reps',
    doseAr: '10 تكرارات',
    cueEn: 'Slide the heel towards you.',
    cueAr: 'اسحب الكعب نحوك.',
    seconds: 3,
  ),
];

Widget _app({bool arabic = false}) {
  return MaterialApp(
    home: Builder(
      builder: (context) => Scaffold(
        body: Center(
          child: ElevatedButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => SessionPlayer(steps: _steps, arabic: arabic),
              ),
            ),
            child: const Text('open'),
          ),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('the session walks the exercises one at a time and ends', (tester) async {
    await tester.pumpWidget(_app());
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    // The first exercise, with its dose and its cue, not the whole list.
    expect(find.text('Ankle pumps'), findsOneWidget);
    expect(find.text('20 reps · 3 s'), findsOneWidget);
    expect(find.text('Move only the ankle.'), findsOneWidget);
    expect(find.text('Exercise 1 of 2'), findsOneWidget);
    expect(find.text('Heel slides'), findsNothing);

    await tester.tap(find.text('Done, next'));
    await tester.pump();
    expect(find.text('Rest'), findsWidgets);

    await tester.tap(find.text('Next exercise'));
    await tester.pump();
    expect(find.text('Heel slides'), findsOneWidget);
    expect(find.text('Exercise 2 of 2'), findsOneWidget);

    // Finishing the last exercise returns to where the session was started.
    await tester.tap(find.text('Done, next'));
    await tester.pumpAndSettle();
    expect(find.text('open'), findsOneWidget);
  });

  testWidgets('the timer runs down and the cue stays on screen', (tester) async {
    await tester.pumpWidget(_app());
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    // The clock starts at zero, so the number on screen is time spent and not
    // a duration dressed up as a countdown.
    expect(find.text('00:00'), findsOneWidget);
    expect(find.text('20 reps · 3 s'), findsOneWidget);

    await tester.tap(find.text('Start'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('00:01'), findsOneWidget);
    expect(find.text('Move only the ankle.'), findsOneWidget);

    await tester.tap(find.text('Pause'));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('00:01'), findsOneWidget);
  });

  testWidgets('the session reads in Arabic when the app is in Arabic', (tester) async {
    await tester.pumpWidget(_app(arabic: true));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text('تحريك الكاحل'), findsOneWidget);
    expect(find.text('التمرين 1 من 2'), findsOneWidget);
    expect(find.text('00:00'), findsOneWidget);
  });
}
