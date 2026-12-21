# Arabic notes

The Arabic is a translation of the English in `lib/core/l10n/strings.dart`. This file records what was checked, so the next person does not have to redo it.

## What was checked

This repo was **sampled, not read end to end**. The sample-entry line and the labels around it were read against their English; the rest of the string table was not.

## Changed

- `example_body` - "The screen is showing sample entries so you can see how it works. They are not your records and nothing was saved."
  The Arabic said `مدخلات تجريبية` (data inputs) for "entries"; the app records knee sessions, not inputs, so it now says `تسجيلات تجريبية`. The same sentence then called them `سجلاتك` - a third word for the same thing inside one string - so that now reads `ليست تسجيلاتك`, and the sentence agrees with itself.

## Not read

Everything else. Treat the absence of findings here as an absence of reading, not as a clean bill.

## How much was looked at

313 pairs were extracted into the review set, out of 492 Arabic strings
in this repo - about 64%. One string was read against its English and
changed; the other 312 were not read. Nothing outside the pair set was
read. This repo is a sample, and the file says so at the top too.

## Second pass, 21 December 2026: app_spec read side by side

Every named pair in `app_spec.dart` read as two tellings of one thing. Five
strings changed in the Arabic, the English untouched:

- the tagline said "from the ward to the stairs" and the Arabic said «من
  الكرسي» - from the chair. Now العنبر.
- heel slides: "hold the bend for five seconds" was «احفظ الثني» - the verb for
  memorising, not holding. Now أبقِ.
- the NHS leaflet line: "this is not a no-pain-no-gain situation" was «ليس «لا
  ألم بلا نتيجة»», which reverses the idiom. Now «ليس من باب «لا نتيجة بلا
  ألم»».
- «الثاني عشر ليس النهاية» for "Twelve weeks is not the end" lost its unit.
- «بحلول السادس» for "by six weeks" (polish).

Not read: the chrome table and the inline screen strings. The log fields were
checked and are correct in both languages - a first pass over them looked
shifted, but that was the extraction pairing Source.labelAr against labelEn,
not the app.
