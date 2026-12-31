import 'package:clock/clock.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/digits.dart';
import '../../core/l10n/strings.dart';
import '../../core/monetize/billing.dart';
import '../../core/monetize/paywall.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/state/app_state.dart';
import '../../data/app_spec.dart';
import '../../spec.dart';

/// The appointment sheet: the record gathered into one page a person can hand
/// over or read out in a consultation.
///
/// It is what Pro adds, next to taking the ads away. The free app keeps every
/// entry, every guide page and the text summary; this page composes the same
/// record for the ten minutes in the room, which the free app does not do.
class ClinicSheetPage extends StatefulWidget {
  const ClinicSheetPage({super.key, required this.state});
  final AppState state;

  @override
  State<ClinicSheetPage> createState() => _ClinicSheetPageState();
}

class _ClinicSheetPageState extends State<ClinicSheetPage> {
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  bool _rewardedView = false;
  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final views = prefs.getInt('sheet_rewarded_views') ?? 0;
    if (!Billing.isPro.value && views > 0) {
      _rewardedView = true;
      await prefs.setInt('sheet_rewarded_views', views - 1);
    }
    if (!mounted) return;
    setState(() => _loading = false);
  }

  /// The same record as text, for pasting into a message to a physiotherapist.
  /// Columns are padded so it stays a table wherever it is pasted, and the
  /// dates are written out in the language of the page.
  List<String> _lines(String lang) {
    final state = widget.state;
    final entries = state.entries;
    final lines = <String>[
      spec.name(lang),
      spec.sheetIntro(lang),
      '',
      '${t('sheet_prepared', lang)}: ${readableDate(clock.now(), lang)}',
      '${t('entries', lang)}: ${lat(entries.length)}',
    ];
    if (spec.stepCount > 0) {
      lines.add('${t('your_progress', lang)}: '
          '${lat(state.doneSteps.length)} ${t('of_word', lang)} ${lat(spec.stepCount)}');
    }
    if (entries.isNotEmpty) {
      final headers = <String>[
        lang == 'ar' ? 'التاريخ' : 'Date',
        for (final field in spec.logFields) _shortLabel(field, lang),
      ];
      final rows = <List<String>>[
        for (final entry in entries)
          <String>[
            shortDate(entry.date, lang),
            for (final field in spec.logFields)
              _value(field, entry.values[field.key] ?? '', lang),
          ],
      ];
      final widths = <int>[
        for (var i = 0; i < headers.length; i++)
          [headers[i].length, ...rows.map((row) => row[i].length)].reduce(
              (a, b) => a > b ? a : b),
      ];
      String pad(List<String> cells) {
        final buffer = StringBuffer();
        for (var i = 0; i < cells.length; i++) {
          buffer.write(cells[i]);
          if (i < cells.length - 1) {
            buffer.write(' ' * (widths[i] - cells[i].length + 2));
          }
        }
        return buffer.toString();
      }

      lines
        ..add('')
        ..add(t('sheet_record', lang))
        ..add(pad(headers))
        ..add(pad([for (final width in widths) '-' * width]));
      for (var i = 0; i < rows.length; i++) {
        lines.add(pad(rows[i]));
        final note = entries[i].note.trim();
        if (note.isNotEmpty) {
          lines.add('  ${t('notes', lang)}: $note');
        }
      }
    }
    if (spec.redFlags.isNotEmpty) {
      lines
        ..add('')
        ..add(t('sheet_ask', lang));
      for (final flag in spec.redFlags.take(3)) {
        lines.add('- ${flag.title(lang)}');
      }
    }
    lines
      ..add('')
      ..add(spec.disclaimer(lang))
      ..add('RoidNet · roidnet.com');
    return lines;
  }

  /// A column heading short enough to fit a phone-width table. The log form
  /// keeps the long label, because there it has a whole row to itself.
  String _shortLabel(LogField field, String lang) {
    const short = <String, List<String>>{
      'pain_before': ['Before', 'قبل'],
      'pain_after': ['After', 'بعد'],
      'swelling': ['Swelling', 'تورم'],
      'walk': ['Walk (min)', 'المشي (د)'],
      'bend': ['Bend (°)', 'الثني (°)'],
    };
    final pair = short[field.key];
    if (pair != null) return lang == 'ar' ? pair[1] : pair[0];
    return field.label(lang);
  }

  /// A stored value as it should read: numbers in Latin digits, a choice in the
  /// language the person is reading, anything else as written.
  String _value(LogField field, Object value, String lang) {
    if (value is num) return lat(value);
    final text = '$value';
    for (final choice in field.choices) {
      if (choice.value == text) return choice.label(lang);
    }
    return text;
  }

  @override
  Widget build(BuildContext context) {
    final lang = widget.state.lang;
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(t('sheet_title', lang), maxLines: 2, overflow: TextOverflow.ellipsis)),
      body: AnimatedBuilder(
        animation: Billing.isPro,
        builder: (context, _) {
          if (!Billing.isPro.value && !_rewardedView && !_loading) {
            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(t('sheet_locked_title', lang),
                            style: theme.textTheme.titleMedium),
                        const SizedBox(height: 8),
                        Text(t('sheet_locked_body', lang),
                            style: const TextStyle(height: 1.5)),
                        const SizedBox(height: 10),
                        Text(spec.proHeadline(lang),
                            style: theme.textTheme.bodySmall),
                        const SizedBox(height: 14),
                        FilledButton(
                          onPressed: () => showPaywall(context, lang: lang),
                          child: Text(t('pro_open', lang)),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          }
          if (_loading) {
            return const Center(child: CircularProgressIndicator());
          }
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
            children: [
              _Header(
                lang: lang,
                entries: widget.state.entries.length,
                done: widget.state.doneSteps.length,
                total: spec.stepCount,
              ),
              const SizedBox(height: 12),
              if (widget.state.entries.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      lang == 'ar'
                          ? 'لا سجلات بعد. سجّل يوماً من شاشة السجل، وسيظهر هنا كصف في الجدول.'
                          : 'No entries yet. Log a day from the log screen and it appears here as a row in the table.',
                      style: const TextStyle(height: 1.5),
                    ),
                  ),
                )
              else
                _RecordTable(entries: widget.state.entries, lang: lang),
              if (spec.redFlags.isNotEmpty) ...[
                const SizedBox(height: 12),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(t('sheet_ask', lang),
                            style: theme.textTheme.titleSmall),
                        const SizedBox(height: 6),
                        for (final flag in spec.redFlags.take(3))
                          Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: Text('· ${flag.title(lang)}',
                                style: const TextStyle(height: 1.4)),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 12),
              Text(spec.disclaimer(lang),
                  style: theme.textTheme.bodySmall),
              const SizedBox(height: 12),
              FilledButton.tonalIcon(
                onPressed: () async {
                  await Clipboard.setData(
                    ClipboardData(text: _lines(lang).join('\n')),
                  );
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context)
                      .showSnackBar(SnackBar(content: Text(t('saved', lang))));
                },
                icon: const Icon(Icons.copy_all_outlined),
                label: Text(t('share_report', lang)),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// The top of the sheet: what this is, when it was prepared, and how far the
/// programme has got. The date is written out, not printed from storage.
class _Header extends StatelessWidget {
  const _Header({
    required this.lang,
    required this.entries,
    required this.done,
    required this.total,
  });

  final String lang;
  final int entries;
  final int done;
  final int total;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(spec.name(lang), style: theme.textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(
              lang == 'ar'
                  ? 'أُعدّ في ${readableDate(clock.now(), lang)}'
                  : 'Prepared ${readableDate(clock.now(), lang)}',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 8),
            Text(
              lang == 'ar'
                  ? '${lat(entries)} سجلاً · ${lat(done)} من ${lat(total)} خطوة منجزة'
                  : '${lat(entries)} entries · ${lat(done)} of ${lat(total)} steps done',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}

/// The record as a table: one row per entry, one column per logged value, with
/// the note under its own row.
///
/// It used to be the stored text run together - "entries: 14", then a range of
/// dates, then rows joined with " | " - which is not a page anyone can hand to
/// a physiotherapist. This is the same data with the dates written out and the
/// numbers in columns that line up.
class _RecordTable extends StatelessWidget {
  const _RecordTable({required this.entries, required this.lang});

  final List<LogEntry> entries;
  final String lang;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    // A free-text answer is not a column: it has no width of its own and it
    // is what the note line under the row is for.
    final fields = spec.logFields
        .where((field) => field.kind != FieldKind.text)
        .toList();
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _cell(
                    context,
                    lang == 'ar' ? 'التاريخ' : 'Date',
                    width: lang == 'ar' ? 74 : 62,
                    header: true,
                  ),
                  for (final field in fields)
                    _cell(
                      context,
                      _label(field),
                      width: _width(field),
                      header: true,
                    ),
                ],
              ),
              Divider(height: 12, color: scheme.outlineVariant),
              for (final entry in entries) ...[
                Row(
                  children: [
                    _cell(context, shortDate(entry.date, lang),
                        width: lang == 'ar' ? 74 : 62),
                    for (final field in fields)
                      _cell(
                        context,
                        _value(field, entry.values[field.key] ?? ''),
                        width: _width(field),
                      ),
                  ],
                ),
                if (entry.note.trim().isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 2, bottom: 4),
                    child: SizedBox(
                      width: 92 + fields.length * 68.0,
                      child: Text(
                        entry.note.trim(),
                        style: theme.textTheme.bodySmall,
                      ),
                    ),
                  ),
                Divider(height: 10, color: scheme.outlineVariant.withValues(alpha: 0.5)),
              ],
            ],
          ),
        ),
      ),
    );
  }

  /// Column widths that keep the whole table inside a 390 dp phone without
  /// scrolling, and let it scroll on a 320 dp one rather than squeeze a number
  /// to nothing.
  double _width(LogField field) {
    switch (field.key) {
      case 'swelling':
        return 64;
      case 'walk':
      case 'bend':
        return 50;
      case 'pain_before':
      case 'pain_after':
        // Wide enough for the header word: at 44 the header broke mid-word,
        // "Befor" over "e", on the table that is the point of the screen.
        return 54;
      default:
        return 48;
    }
  }

  String _label(LogField field) {
    const short = <String, List<String>>{
      'pain_before': ['Before', 'قبل'],
      'pain_after': ['After', 'بعد'],
      'swelling': ['Swelling', 'تورم'],
      'walk': ['Walk (min)', 'المشي (د)'],
      'bend': ['Bend (°)', 'الثني (°)'],
    };
    final pair = short[field.key];
    return pair == null ? field.label(lang) : (lang == 'ar' ? pair[1] : pair[0]);
  }

  String _value(LogField field, Object value) {
    if (value is num) return lat(value);
    final text = '$value';
    for (final choice in field.choices) {
      if (choice.value == text) return choice.label(lang);
    }
    return text;
  }

  Widget _cell(
    BuildContext context,
    String text, {
    required double width,
    bool header = false,
  }) {
    return Container(
      width: width,
      padding: const EdgeInsetsDirectional.only(end: 6),
      child: Text(
        text,
        style: header
            ? Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w700,
                )
            : const TextStyle(height: 1.3),
      ),
    );
  }
}
