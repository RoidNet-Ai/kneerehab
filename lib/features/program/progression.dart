/// Pain-guided progression for the knee and hip plan.
///
/// The app used to show a fixed twelve-week plan and never change it, which is
/// a PDF with buttons. This file is the part that coaches: it reads the pain
/// the person logged after their last session, compares it with the session
/// before, and decides whether they advance, hold, step back or rest - and it
/// says why, in the numbers they typed.
///
/// Where the thresholds come from. The NHS leaflet this app follows (West
/// Suffolk Hospital, "Advice following total knee replacements for remote
/// patients", Physiotherapy reference 6764-1) does not give a number. It says
/// exercises may cause the knee to feel tight and uncomfortable, that this is
/// normal "providing this is tolerable for you", and that you should "ease
/// back if they cause severe or extreme pain". That is a range in words, not a
/// figure, so the numbers below are this app's conservative reading of it:
/// 3 and under is the discomfort the leaflet calls tolerable, 4 to 6 is beyond
/// it, and 7 and above is the severe or extreme pain it says to ease back on.
/// They are constants with a name so the reading is visible and changeable in
/// one place, not buried in a widget.
library;

/// The worst pain, after a session, that the app still treats as the tolerable
/// discomfort the leaflet describes. Above this the plan stops climbing.
const int tolerablePain = 3;

/// The pain, after a session, at which the leaflet's "severe or extreme pain"
/// is taken to begin, so the plan steps back rather than holding.
const int severePain = 7;

/// The self-scored swelling, 0 to 10, at which the app treats the swelling as
/// one that has not settled. The leaflet says swelling is expected but "should
/// always decrease when the leg is elevated", so a high score here is treated
/// as a session that was too much rather than as a normal day.
const int unsettledSwelling = 6;

/// How much the pain has to rise, against the session before, for the app to
/// name the rise in its reason. The leaflet asks the person to ease back on
/// pain that is getting worse, so a rise of two points is worth saying out
/// loud even when the number is still low.
const int riseWorthNaming = 2;

enum Progression {
  /// The last session was inside the tolerable range: climb.
  advance,

  /// The pain was past tolerable but not severe: do the same stage again.
  hold,

  /// The pain was severe, or climbed sharply: go back a stage.
  stepBack,

  /// Swelling that has not settled: today is rest and elevation.
  rest,
}

/// One decision, with the words the person reads. The reason is not a
/// decoration: it names the number they logged, so they can check it against
/// what they felt.
class ProgressionDecision {
  const ProgressionDecision({
    required this.action,
    required this.reasonEn,
    required this.reasonAr,
    required this.nextEn,
    required this.nextAr,
  });

  final Progression action;
  final String reasonEn;
  final String reasonAr;
  final String nextEn;
  final String nextAr;

  String reason(String lang) => lang == 'ar' ? reasonAr : reasonEn;
  String next(String lang) => lang == 'ar' ? nextAr : nextEn;
}

/// Decides what the next session is, from what the person logged.
///
/// [painAfter] is the pain they scored after the last session, 0 to 10.
/// [painBefore] is the same session's score before it, used only to name a
/// rise. [swelling] is their 0 to 10 swelling score for that day.
ProgressionDecision decideProgression({
  required int painAfter,
  int? painBefore,
  int swelling = 0,
}) {
  final pain = painAfter.clamp(0, 10);
  final rose = painBefore != null && pain - painBefore >= riseWorthNaming;

  if (swelling >= unsettledSwelling && pain >= tolerablePain + 1) {
    return ProgressionDecision(
      action: Progression.rest,
      reasonEn: 'Swelling scored $swelling out of 10 and pain after the session '
          'was $pain. The leaflet says swelling should settle when the leg is '
          'elevated, so this is treated as a session that was too much.',
      reasonAr: 'التورم $swelling من 10 والألم بعد الجلسة $pain. تقول النشرة إن '
          'التورم يجب أن يخف عند رفع الساق، لذا يُعد هذا اليوم جهداً زائداً.',
      nextEn: 'General information: many leaflets suggest rest, elevation and '
          'ice, and checking with your team before the next session. '
          'This app does not decide for you.',
      nextAr: 'ارتح اليوم: ارفع الساق وضع الثلج حتى عشر دقائق في المرة. إن خف '
          'التورم وكان الألم $tolerablePain أو أقل غداً، فأعد المرحلة نفسها.',
    );
  }

  if (pain >= severePain) {
    final rise = rose
        ? ' and it rose from $painBefore'
        : '';
    return ProgressionDecision(
      action: Progression.stepBack,
      reasonEn: 'Pain after the last session was $pain out of 10$rise. The '
          'leaflet says to ease back when exercises cause severe pain, so the '
          'plan goes back a stage rather than pushing on.',
      reasonAr: 'الألم بعد الجلسة الأخيرة $pain من 10$rise. تقول النشرة إن عليك '
          'التخفيف عند الألم الشديد، لذا يعود البرنامج مرحلة إلى الوراء بدل '
          'الاستمرار.',
      nextEn: 'General information: leaflets say to ease back with severe pain '
          'and contact your team if it does not settle. This app does not '
          'decide your stage for you.',
      nextAr: 'عد مرحلة واحدة وأدّها بجهد يبقي الألم عند $tolerablePain أو أقل. '
          'وحين تبقى بعد المرحلة عند $tolerablePain أو أقل في جلستين متتاليتين '
          'يتقدّم بك البرنامج من جديد.',
    );
  }

  if (pain >= tolerablePain + 1) {
    final rise = rose
        ? ' and it rose from $painBefore'
        : '';
    return ProgressionDecision(
      action: Progression.hold,
      reasonEn: 'Pain after the last session was $pain out of 10$rise, which is '
          'past the $tolerablePain the plan climbs on. That is not a warning '
          'sign on its own, but it is not a green light either.',
      reasonAr: 'الألم بعد الجلسة الأخيرة $pain من 10$rise، وهو أعلى من '
          '$tolerablePain الذي يتقدّم عنده البرنامج. هذا ليس إنذاراً بحد ذاته، '
          'وليس ضوءاً أخضر كذلك.',
      nextEn: 'General information: many people repeat a stage when pain is '
          'above the tolerable range. Check with your team; this app does '
          'not decide for you.',
      nextAr: 'أعد هذه المرحلة مرة واحدة. وإن انتهت الجلسة التالية عند '
          '$tolerablePain أو أقل، تقدّم بك البرنامج.',
    );
  }

  final rise = rose
      ? ' even though it rose from $painBefore'
      : '';
  return ProgressionDecision(
    action: Progression.advance,
    reasonEn: 'Pain after the last session was $pain out of 10$rise, inside the '
        'tolerable range the leaflet describes. Only your team can say when '
        'to change stage; this is general information, not advice for you.',
    reasonAr: 'الألم بعد الجلسة الأخيرة $pain من 10$rise، وهو داخل المدى '
        'المحتمل الذي تصفه النشرة. وهذه هي الإشارة إلى زيادة الحمل.',
    nextEn: 'Keep following the stage your team approved. Ask them before '
        'moving on or adding load.',
    nextAr: 'انتقل إلى المرحلة التالية، وأبقِ الألم عند $tolerablePain أو أقل '
        'أثناء أدائها.',
  );
}
