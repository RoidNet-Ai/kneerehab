import 'package:material_ui/material_ui.dart';

import '../../core/l10n/digits.dart';
import '../../core/state/app_state.dart';

/// The week's prescription and whether it is working: the actual exercises,
/// sets and holds for the stage you are in, plus pain before and after each
/// session. Only this app has it.
class SignatureSection extends StatelessWidget {
  const SignatureSection({super.key, required this.state});

  final AppState state;

  static const _plan = <List<List<String>>>[
    [['Ankle pumps', '20 reps', '3x daily'], ['Quadriceps squeeze', '10 x 5 s', '3x daily'], ['Heel slides', '10 reps', '2x daily']],
    [['Quadriceps squeeze', '10 x 5 s', '3x daily'], ['Straight leg raise', '10 reps', '2x daily'], ['Sit to stand', '10 reps', '2x daily']],
    [['Heel slides', '10 x 5 s', '3x daily'], ['Sit to stand', '10 reps', '3x daily'], ['Step ups, low step', '8 each leg', '1x daily']],
    [['Heel slides to 90', '10 x 5 s', '3x daily'], ['Sit to stand, no arms', '10 reps', '2x daily'], ['Walking, frame-free', '10 min', '2x daily']],
    [['Step downs, low step', '8 each leg', '1x daily'], ['Calf raises', '12 reps', '2x daily'], ['Walking', '15 min', '1x daily']],
    [['Mini squats', '10 reps', '1x daily'], ['Calf raises', '15 reps', '2x daily'], ['Single-leg stand', '10 s each', '2x daily']],
    [['Mini squats with band', '10 reps', '2x daily'], ['Step downs', '10 each leg', '1x daily'], ['Walking', '20 min', '1x daily']],
    [['Leg press or band squat', '3 x 8', '1x daily'], ['Single-leg stand', '20 s each', '2x daily'], ['Walking', '20 min', '4x weekly']],
    [['Leg press or band squat', '3 x 10', '1x daily'], ['Step ups with weight', '8 each leg', '1x daily'], ['Balance, eyes closed', '10 s each', '2x daily']],
    [['Leg press or band squat', '3 x 12', '1x daily'], ['Hamstring curl with band', '3 x 10', '1x daily'], ['Walking', '30 min', '3x weekly']],
    [['Split squat, supported', '3 x 8 each', '1x daily'], ['Calf raise, single leg', '3 x 10', '1x daily'], ['Cycling or swimming', '20 min', '2x weekly']],
    [['Split squat, supported', '3 x 10 each', '1x daily'], ['Step down, slow', '3 x 8 each', '1x daily'], ['Keep two strength days a week', 'for a year', 'weekly']],
  ];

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

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                lang == 'ar' ? 'وصفة الأسبوع' : "This week's prescription",
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            Text('${lang == 'ar' ? 'الأسبوع' : 'Week'} ${lat(week + 1)}',
                style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
        const SizedBox(height: 8),
        for (final row in _plan[week])
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              children: [
                Expanded(
                  flex: 5,
                  child: Text(row[0], style: const TextStyle(fontWeight: FontWeight.w600)),
                ),
                Expanded(
                  flex: 3,
                  child: Text(row[1], style: Theme.of(context).textTheme.bodySmall),
                ),
                Expanded(
                  flex: 3,
                  child: Text(row[2],
                      textAlign: TextAlign.end,
                      style: Theme.of(context).textTheme.bodySmall),
                ),
              ],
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
