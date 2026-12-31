import 'package:material_ui/material_ui.dart';

import '../../core/l10n/digits.dart';
import '../../core/l10n/strings.dart';
import '../../core/state/app_state.dart';
import '../../core/widgets/widgets.dart';
import '../../data/app_spec.dart';
import 'progression.dart';

/// The stage the person is on: the first week with anything still undone.
/// Today's card and the week list both read it, so they cannot disagree.
int currentStage(AppState state) {
  for (var w = 0; w < spec.weeks.length; w++) {
    for (var s = 0; s < spec.weeks[w].steps.length; s++) {
      if (!state.isStepDone('w${w}s$s')) return w;
    }
  }
  return spec.weeks.isEmpty ? 0 : spec.weeks.length - 1;
}

class ProgramPage extends StatelessWidget {
  const ProgramPage({super.key, required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    final lang = state.lang;
    final done = state.doneSteps.length;
    final total = spec.stepCount;
    return Scaffold(
      appBar: AppBar(title: Text(t('programme', lang), maxLines: 2, overflow: TextOverflow.ellipsis)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        children: [
          _ProgressionCard(state: state),
          const SizedBox(height: 12),
          _TodayCard(state: state),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          // A slash between numbers reorders in a
                          // right-to-left line, so Arabic gets the word.
                          lang == 'ar'
                              ? '${lat(done)} من ${lat(total)} ${t('completed', lang)}'
                              : '${lat(done)} / ${lat(total)} ${t('completed', lang)}',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                      Pill(percentLabel(total == 0 ? 0 : done * 100 ~/ total)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ProgressLine(value: total == 0 ? 0 : done / total),
                ],
              ),
            ),
          ),
          for (var w = 0; w < spec.weeks.length; w++) ...[
            // The section label used to hold the space between weeks. Without
            // it the cards ran together into one continuous band, which made
            // an eight-week programme read as one list.
            const SizedBox(height: 14),
            // No section label here: every week title already opens with the
            // week ("Week 6: the review"), so a label above it printed the week
            // twice - "Week 6 - Week 6: the review".
            Card(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                      child: Text(spec.weeks[w].title(lang),
                          style: Theme.of(context).textTheme.titleMedium),
                    ),
                    // The stage the person is on is ticked in the Today card
                    // above. Listing the same steps again here with a second
                    // set of boxes made two things look like five.
                    if (w == currentStage(state))
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                        child: Text(
                          lang == 'ar'
                              ? 'هذه مرحلتك الآن: ${lat(_doneInWeek(state, w))} من ${lat(spec.weeks[w].steps.length)} منجزة. الخطوات الباقية في بطاقة اليوم أعلاه.'
                              : 'This is your current stage: ${lat(_doneInWeek(state, w))} of ${lat(spec.weeks[w].steps.length)} done. The remaining steps are in the Today card above.',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      )
                    else
                      for (var s = 0; s < spec.weeks[w].steps.length; s++)
                        CheckboxListTile(
                          value: state.isStepDone('w${w}s$s'),
                          onChanged: (_) => state.toggleStep('w${w}s$s'),
                          controlAffinity: ListTileControlAffinity.leading,
                          title: Text(
                            spec.weeks[w].steps[s].title(lang),
                            style: const TextStyle(fontSize: 15),
                          ),
                        ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}


/// What the last logged session says about the next one. The plan used to be
/// the same twelve weeks for everyone; this is the part that reads the pain the
/// person scored and decides whether to climb, hold, step back or rest, in the
/// numbers they typed rather than in a generic instruction.
int _doneInWeek(AppState state, int week) {
  var done = 0;
  for (var s = 0; s < spec.weeks[week].steps.length; s++) {
    if (state.isStepDone('w${week}s$s')) done++;
  }
  return done;
}

class _ProgressionCard extends StatelessWidget {
  const _ProgressionCard({required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final lang = state.lang;
    final ar = lang == 'ar';
    final scheme = Theme.of(context).colorScheme;
    final entries = state.entries;
    if (entries.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                ar ? 'جلستك الأخيرة بمعلومات عامة' : 'Your last session, in general terms',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 6),
              Text(
                ar
                    ? 'سجّل الألم بعد الجلسة لترى معلومات عامة بجانب سجلك. فريقك وحده ينصحك بما يناسبك.'
                    : 'Log pain after a session to see general leaflet information beside your record. Only your team can advise you.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      );
    }
    final latest = entries.first;
    final painAfter = (latest.values['pain_after'] as num?)?.toInt();
    if (painAfter == null) {
      return const SizedBox.shrink();
    }
    final decision = decideProgression(
      painAfter: painAfter,
      painBefore: (latest.values['pain_before'] as num?)?.toInt(),
      swelling: (latest.values['swelling'] as num?)?.toInt() ?? 0,
    );
    final tone = switch (decision.action) {
      Progression.advance => scheme.primary,
      Progression.hold => scheme.tertiary,
      Progression.stepBack => scheme.error,
      Progression.rest => scheme.error,
    };
    final headline = switch (decision.action) {
      Progression.advance => ar ? 'معلومات عامة عن التقدم' : 'General information',
      Progression.hold => ar ? 'معلومات عامة عن الثبات' : 'General information',
      Progression.stepBack => ar ? 'خفف واتصل بفريقك' : 'Ease back, ask your team',
      Progression.rest => ar ? 'راحة ومعلومات عامة' : 'Rest: general information',
    };
    return Card(
      color: tone.withValues(alpha: 0.07),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.insights_outlined, size: 18, color: tone),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    ar ? 'جلستك الأخيرة بمعلومات عامة' : 'Your last session, in general terms',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              headline,
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(color: tone, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Text(
              decision.reason(lang),
              style: const TextStyle(height: 1.5),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                color: scheme.surfaceContainerHighest.withValues(alpha: 0.6),
              ),
              child: Text(
                decision.next(lang),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(height: 1.5),
              ),
            ),
          ],
        ),
      ),
    );
  }
}


/// The three things to do today, from the stage the person is on.
///
/// The programme used to open on "0 of 36 completed", which is honest and is
/// also the least useful thing to say to someone starting rehab. Today's steps
/// are what they open the app for; the total is context, not the headline.
class _TodayCard extends StatelessWidget {
  const _TodayCard({required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final lang = state.lang;
    final ar = lang == 'ar';
    final scheme = Theme.of(context).colorScheme;
    if (spec.weeks.isEmpty) return const SizedBox.shrink();

    final week = currentStage(state);
    final steps = <int>[];
    for (var s = 0; s < spec.weeks[week].steps.length; s++) {
      if (!state.isStepDone('w${week}s$s')) steps.add(s);
    }
    if (steps.isEmpty) return const SizedBox.shrink();
    final shown = steps.take(3).toList();

    return Card(
      color: scheme.primary.withValues(alpha: 0.06),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              ar ? 'اليوم' : 'Today',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 2),
            Text(
              spec.weeks[week].title(lang),
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 6),
            for (final index in shown)
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                value: false,
                onChanged: (_) => state.toggleStep('w${week}s$index'),
                title: Text(spec.weeks[week].steps[index].title(lang), maxLines: 2, overflow: TextOverflow.ellipsis),
              ),
            if (steps.length > shown.length)
              Padding(
                padding: const EdgeInsets.only(top: 4, bottom: 4),
                child: Text(
                  ar
                      ? 'و${lat(steps.length - shown.length)} خطوات أخرى في هذه المرحلة أدناه'
                      : 'and ${lat(steps.length - shown.length)} more in this stage, below',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
