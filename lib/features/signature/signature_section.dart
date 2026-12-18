import 'package:material_ui/material_ui.dart';

import '../../core/l10n/digits.dart';
import '../../core/state/app_state.dart';

/// The bend dial: knee flexion as an arc against the week's target. Only this
/// app has it, because only this app asks for a number of degrees.
class SignatureSection extends StatelessWidget {
  const SignatureSection({super.key, required this.state});

  final AppState state;

  static const _targets = <int>[70, 80, 90, 90, 100, 110, 115, 120, 125, 130, 130, 135];

  @override
  Widget build(BuildContext context) {
    final lang = state.lang;
    final bends = state.entries
        .where((e) => e.values['bend'] is num)
        .map((e) => (e.values['bend'] as num).toInt())
        .toList();
    final best = bends.isEmpty ? 0 : bends.reduce((a, b) => a > b ? a : b);
    final doneSteps = state.doneSteps.length;
    final week = (doneSteps ~/ 3).clamp(0, 11);
    final target = _targets[week];
    final scheme = Theme.of(context).colorScheme;
    final ratio = (best / target).clamp(0.0, 1.0).toDouble();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          lang == 'ar' ? 'ثني الركبة' : 'Knee bend',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            SizedBox(
              width: 96,
              height: 96,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 96,
                    height: 96,
                    child: CircularProgressIndicator(
                      value: ratio,
                      strokeWidth: 9,
                      backgroundColor: scheme.surfaceContainerHighest,
                    ),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        bends.isEmpty ? '--' : lat(best),
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                      Text(lang == 'ar' ? 'درجة' : 'deg',
                          style: Theme.of(context).textTheme.bodySmall),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${lang == 'ar' ? 'هدف الأسبوع' : 'Week target'}: ${lat(target)}',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    lang == 'ar'
                        ? 'سجّل الثني في السجل بعد كل جلسة. الهدف يتحرك مع الأسابيع المنجزة.'
                        : 'Log the bend after each session. The target moves with the weeks you complete.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}
