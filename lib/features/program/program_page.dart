import 'package:material_ui/material_ui.dart';

import '../../core/l10n/digits.dart';
import '../../core/l10n/strings.dart';
import '../../core/state/app_state.dart';
import '../../core/widgets/widgets.dart';
import '../../data/app_spec.dart';
import 'progression.dart';

class ProgramPage extends StatelessWidget {
  const ProgramPage({super.key, required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    final lang = state.lang;
    final done = state.doneSteps.length;
    final total = spec.stepCount;
    return Scaffold(
      appBar: AppBar(title: Text(t('programme', lang))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        children: [
          _ProgressionCard(state: state),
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
                          '${lat(done)} / ${lat(total)} ${t('completed', lang)}',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                      Pill('${lat((total == 0 ? 0 : done * 100 ~/ total))}%'),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ProgressLine(value: total == 0 ? 0 : done / total),
                ],
              ),
            ),
          ),
          for (var w = 0; w < spec.weeks.length; w++) ...[
            SectionLabel('${t('week_n', lang)} ${lat(w + 1)}'),
            Card(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                      child: Text(spec.weeks[w].title(lang),
                          style: Theme.of(context).textTheme.titleSmall),
                    ),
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
                ar ? 'ما تقوله جلستك الأخيرة' : 'What your last session says',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 6),
              Text(
                ar
                    ? 'سجّل الألم بعد أول جلسة، وسيقرأ التطبيق الرقم ويخبرك هل تتقدم أو تثبت أو تعود مرحلة، مع السبب.'
                    : 'Log the pain after your first session and the app reads the number: it tells you whether to climb, hold or go back a stage, and why.',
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
      Progression.advance => ar ? 'تتقدّم مرحلة' : 'Move up a stage',
      Progression.hold => ar ? 'أعد هذه المرحلة' : 'Repeat this stage',
      Progression.stepBack => ar ? 'ارجع مرحلة' : 'Go back a stage',
      Progression.rest => ar ? 'ارتح اليوم' : 'Rest today',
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
                    ar ? 'ما تقوله جلستك الأخيرة' : 'What your last session says',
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
