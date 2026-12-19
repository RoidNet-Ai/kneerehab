import 'package:material_ui/material_ui.dart';

import '../../core/l10n/arabic.dart';
import '../../core/l10n/digits.dart';
import '../../core/state/app_state.dart';
import '../session/session_player.dart';

/// One exercise: both languages, the dose, how often, the one cue that keeps
/// it safe, and how long a person should spend on it.
class _Ex {
  const _Ex(this.en, this.ar, this.doseEn, this.doseAr, this.freqEn, this.freqAr,
      this.cueEn, this.cueAr, this.seconds);

  final String en;
  final String ar;
  final String doseEn;
  final String doseAr;
  final String freqEn;
  final String freqAr;
  final String cueEn;
  final String cueAr;
  final int seconds;

  String name(bool arabic) => arabic ? ar : en;
  String dose(bool arabic) => arabic ? doseAr : doseEn;
  String freq(bool arabic) => arabic ? freqAr : freqEn;
  String cue(bool arabic) => arabic ? cueAr : cueEn;

  SessionStep step(bool arabic) => SessionStep(
        nameEn: en,
        nameAr: ar,
        doseEn: doseEn,
        doseAr: doseAr,
        cueEn: cueEn,
        cueAr: cueAr,
        seconds: seconds,
      );
}

/// The week's prescription and whether it is working: the actual exercises,
/// sets and holds for the stage you are in, walked through one at a time with
/// a timer and the cue that keeps the movement safe, plus pain before and
/// after each session. Only this app has it.
class SignatureSection extends StatelessWidget {
  const SignatureSection({super.key, required this.state});

  final AppState state;

  static const _lib = <String, _Ex>{
    'ankle': _Ex('Ankle pumps', 'تحريك الكاحل', '20 reps', '20 تكرار', '3x daily', '3 مرات يومياً',
        'Move only the ankle and keep the knee still. This is for circulation, not strength.',
        'حرّك الكاحل فقط وأبقِ الركبة ثابتة. هذا للدورة الدموية لا للقوة.', 40),
    'quad': _Ex('Quadriceps squeeze', 'شد الفخذ الأمامي', '10 x 5 s', '10 × 5 ثوانٍ', '3x daily', '3 مرات يومياً',
        'Press the back of the knee down into the bed, hold five seconds, then let go slowly.',
        'اضغط خلف الركبة نحو الفراش، اثبت خمس ثوانٍ، ثم ارخِ ببطء.', 60),
    'heel': _Ex('Heel slides', 'سحب الكعب', '10 reps', '10 تكرارات', '2x daily', 'مرتان يومياً',
        'Slide the heel towards you as far as it goes without forcing it.',
        'اسحب الكعب نحوك إلى أقصى مدى دون إجبار.', 60),
    'slr': _Ex('Straight leg raise', 'رفع الساق مستقيمة', '10 reps', '10 تكرارات', '2x daily', 'مرتان يومياً',
        'Keep the knee locked and lift the whole leg, no higher than the other knee.',
        'أبقِ الركبة مشدودة وارفع الساق كاملة، لا أعلى من الركبة الأخرى.', 60),
    'sitstand': _Ex('Sit to stand', 'الوقوف من الجلوس', '10 reps', '10 تكرارات', '2x daily', 'مرتان يومياً',
        'Nose over toes, push through both feet, and sit down slowly rather than dropping.',
        'الأنف فوق أطراف القدمين، ادفع بالقدمين، واجلس ببطء لا تسقط.', 60),
    'stepup': _Ex('Step ups, low step', 'صعود درجة منخفضة', '8 each leg', '8 لكل ساق', '1x daily', 'مرة يومياً',
        'Hold something stable. The knee must not roll inwards as you push up.',
        'أمسك شيئاً ثابتاً. لا تدع الركبة تنحرف للداخل أثناء الدفع.', 70),
    'heel90': _Ex('Heel slides to 90', 'سحب الكعب إلى 90', '10 x 5 s', '10 × 5 ثوانٍ', '3x daily', '3 مرات يومياً',
        'Stop at 90 degrees, at the point of a stretch rather than a pain.',
        'توقف عند 90 درجة، عند حد الشد لا الألم.', 70),
    'sitstand2': _Ex('Sit to stand, no arms', 'الوقوف من الجلوس دون اليدين', '10 reps', '10 تكرارات', '2x daily', 'مرتان يومياً',
        'Cross your arms and use the legs only. Slow down rather than fall back.',
        'شبّك ذراعيك واستخدم الساقين فقط. تمهّل بدل أن تسقط للخلف.', 60),
    'walk': _Ex('Walking', 'المشي', '10 min', '10 دقائق', '2x daily', 'مرتان يومياً',
        'Short steps, even pace, no limp. Walk on flat ground and stop if the knee swells.',
        'خطوات قصيرة وإيقاع منتظم دون عرج. امشِ على أرض مستوية وتوقف إن تورمت الركبة.', 600),
    'stepdown': _Ex('Step downs, low step', 'نزول درجة منخفضة', '8 each leg', '8 لكل ساق', '1x daily', 'مرة يومياً',
        'Slow on the way down. The lowering is the exercise, not the step up.',
        'ببطء في النزول. الإنزال هو التمرين لا الصعود.', 70),
    'calf': _Ex('Calf raises', 'رفع السمانة', '12 reps', '12 تكرار', '2x daily', 'مرتان يومياً',
        'Rise onto the balls of the feet and come down slowly. Hold a counter for balance.',
        'ارفع على مشط القدم وانزل ببطء. أمسك الطاولة للتوازن.', 50),
    'minisquat': _Ex('Mini squats', 'قرفصاء صغيرة', '10 reps', '10 تكرارات', '1x daily', 'مرة يومياً',
        'Knees over toes, sit back as if to a chair, no deeper than comfortable.',
        'الركبتان فوق القدمين، اجلس للخلف كأنك تجلس على كرسي، لا أعمق من المريح.', 60),
    'singleleg': _Ex('Single-leg stand', 'الوقوف على ساق واحدة', '10 s each', '10 ثوانٍ لكل ساق', '2x daily', 'مرتان يومياً',
        'Hold a counter. Stand tall and do not let the hip drop on the standing side.',
        'أمسك الطاولة. قف مستقيماً ولا تدع الورك يهبط في جهة الساق الواقفة.', 40),
    'bandsq': _Ex('Mini squats with band', 'قرفصاء مع شريط', '10 reps', '10 تكرارات', '2x daily', 'مرتان يومياً',
        'Band above the knees, push the knees out against it as you sit back.',
        'الشريط فوق الركبتين، ادفع الركبتين للخارج ضد الشريط أثناء الجلوس للخلف.', 60),
    'walk20': _Ex('Walking', 'المشي', '20 min', '20 دقيقة', '1x daily', 'مرة يومياً',
        'Flat ground, even pace. If it swells the next morning, the distance was too much.',
        'أرض مستوية وإيقاع منتظم. إن تورمت في الصباح التالي فالمسافة كانت أكثر من اللازم.', 1200),
    'legpress': _Ex('Leg press or band squat', 'دفع الساق أو قرفصاء بالشريط', '3 x 8', '3 × 8', '1x daily', 'مرة يومياً',
        'Push through the whole foot, not the toes, and do not lock the knee at the top.',
        'ادفع بالقدم كاملة لا بأطراف الأصابع، ولا تقفل الركبة في الأعلى.', 240),
    'balanceclosed': _Ex('Balance, eyes closed', 'توازن بعينين مغمضتين', '10 s each', '10 ثوانٍ لكل ساق', '2x daily', 'مرتان يومياً',
        'Stand within reach of a counter. If you cannot hold it, keep the eyes open.',
        'قف قريباً من الطاولة. إن لم تستطع الثبات فأبقِ عينيك مفتوحتين.', 40),
    'hamstring': _Ex('Hamstring curl with band', 'ثني الخلفية بالشريط', '3 x 10', '3 × 10', '1x daily', 'مرة يومياً',
        'Curl the heel towards the seat slowly, and let it back slower than you curled it.',
        'اسحب الكعب نحو المقعد ببطء، وأعده أبطأ مما سحبته.', 180),
    'split': _Ex('Split squat, supported', 'قرفصاء مشقوقة بدعم', '3 x 8 each', '3 × 8 لكل ساق', '1x daily', 'مرة يومياً',
        'Hold a chair. Drop the back knee straight down, keep the front knee over the foot.',
        'أمسك كرسياً. أنزل الركبة الخلفية عمودياً، وأبقِ الأمامية فوق القدم.', 180),
    'singcalf': _Ex('Calf raise, single leg', 'رفع السمانة على ساق واحدة', '3 x 10', '3 × 10', '1x daily', 'مرة يومياً',
        'Hold a counter. All the way up, and all the way down under control.',
        'أمسك الطاولة. إلى أعلى المدى، وإلى أسفل المدى بتحكم.', 120),
    'bike': _Ex('Cycling or swimming', 'دراجة أو سباحة', '20 min', '20 دقيقة', '2x weekly', 'مرتان أسبوعياً',
        'Seat high enough that the knee never bends past a right angle.',
        'اجعل المقعد عالياً بحيث لا تنثني الركبة أكثر من زاوية قائمة.', 1200),
    'maintain': _Ex('Keep two strength days a week', 'حافظ على يومي قوة أسبوعياً', 'for a year', 'لمدة سنة', 'weekly', 'أسبوعياً',
        'Strength kept is the difference between a good knee and a knee that flares again.',
        'القوة المحفوظة هي الفرق بين ركبة جيدة وركبة تعود للالتهاب.', 300),
  };

  static const _plan = <List<String>>[
    ['ankle', 'quad', 'heel'],
    ['quad', 'slr', 'sitstand'],
    ['heel', 'sitstand', 'stepup'],
    ['heel90', 'sitstand2', 'walk'],
    ['stepdown', 'calf', 'walk'],
    ['minisquat', 'calf', 'singleleg'],
    ['bandsq', 'stepdown', 'walk20'],
    ['legpress', 'singleleg', 'walk20'],
    ['legpress', 'stepup', 'balanceclosed'],
    ['legpress', 'hamstring', 'walk20'],
    ['split', 'singcalf', 'bike'],
    ['split', 'stepdown', 'maintain'],
  ];

  void _play(BuildContext context, List<String> ids) {
    final arabic = state.lang == 'ar';
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => SessionPlayer(
          steps: [for (final id in ids) _lib[id]!.step(arabic)],
          arabic: arabic,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lang = state.lang;
    final doneSteps = state.displayDoneSteps;
    final week = (doneSteps ~/ 3).clamp(0, 11);
    final scheme = Theme.of(context).colorScheme;

    final sessions = state.displayEntries
        .where((e) => e.values['pain_before'] is num && e.values['pain_after'] is num)
        .take(10)
        .toList();
    double avg(Iterable<num> values) =>
        values.isEmpty ? 0 : values.reduce((a, b) => a + b) / values.length;
    final before = avg(sessions.map((e) => (e.values['pain_before'] as num)));
    final after = avg(sessions.map((e) => (e.values['pain_after'] as num)));
    final delta = sessions.isEmpty ? 0.0 : after - before;
    final verdict = sessions.isEmpty
        ? (lang == 'ar' ? 'لا توجد جلسات مسجلة بعد' : 'No sessions logged yet')
        : delta <= -0.5
            ? (lang == 'ar' ? 'الألم ينخفض بعد الجلسة' : 'Pain is lower after the session')
            : delta >= 0.5
                ? (lang == 'ar' ? 'الألم يرتفع بعد الجلسة، راجع الحجم' : 'Pain rises after the session, review the load')
                : (lang == 'ar' ? 'الألم ثابت حول الجلسة' : 'Pain is steady around the session');

    final today = _plan[week];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Spacer(),
            Text(lang == 'ar' ? 'الأسبوع ${arOrdinal(week + 1)}' : 'Week ${lat(week + 1)}',
                style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
        const SizedBox(height: 10),
        FilledButton.icon(
          onPressed: () => _play(context, today),
          icon: const Icon(Icons.play_arrow),
          label: Text(lang == 'ar' ? 'ابدأ جلسة اليوم' : "Start today's session"),
        ),
        const SizedBox(height: 4),
        Text(
          lang == 'ar'
              ? 'التطبيق يمشي معك خلال التمارين: مؤقت لكل تمرين، وتلميح واحد للوضعية، وراحة بينها.'
              : 'The app walks you through the exercises: a timer for each one, a single form cue, and a rest between them.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 12),
        for (final id in today)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: () => _play(context, [id]),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                child: Row(
                  children: [
                    Expanded(
                      flex: 5,
                      child: Text(_lib[id]!.name(lang == 'ar'),
                          style: const TextStyle(fontWeight: FontWeight.w600)),
                    ),
                    Expanded(
                      flex: 3,
                      child: Text(_lib[id]!.dose(lang == 'ar'),
                          style: Theme.of(context).textTheme.bodySmall),
                    ),
                    Expanded(
                      flex: 3,
                      child: Text(_lib[id]!.freq(lang == 'ar'),
                          textAlign: TextAlign.end,
                          style: Theme.of(context).textTheme.bodySmall),
                    ),
                    // The glyph sat against the frequency with no gap:
                    // "1x daily" then the play arrow, reading as one word.
                    const SizedBox(width: 10),
                    Icon(Icons.play_circle_outline, size: 20, color: scheme.primary),
                  ],
                ),
              ),
            ),
          ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: scheme.surfaceContainerHighest.withValues(alpha: 0.5),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                lang == 'ar' ? 'هل تنفع الجلسات؟' : 'Are the sessions helping?',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 6),
              Text(
                sessions.isEmpty
                    ? verdict
                    : '${lang == 'ar' ? 'قبل' : 'before'} ${lat(before.toStringAsFixed(1))} · '
                        '${lang == 'ar' ? 'بعد' : 'after'} ${lat(after.toStringAsFixed(1))} · $verdict',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 4),
              Text(
                lang == 'ar'
                    ? 'سجّل الألم قبل الجلسة وبعدها في السجل، فيقرأ التطبيق الفرق لا الانطباع.'
                    : 'Log pain before and after each session, so the app reads the difference rather than the impression.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
