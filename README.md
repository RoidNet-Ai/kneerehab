# kneerehab

Twelve-week knee and hip replacement recovery program: daily exercises, walking targets, swelling and pain log, and the signs that need the surgical team.

- Package: `com.roidnet.kneerehab`
- Name: Knee & Hip Rehab Plan / خطة تأهيل الركبة والورك
- Content: 53 guide entries in English and Arabic, 9 sections, 12 programme weeks, 6 log fields.
- Languages: English and Arabic, full RTL, Latin digits.
- Storage: on device only (shared_preferences). No account, no network calls, no analytics, no ads.

## Checks

```
flutter pub get
flutter analyze
flutter test
```

`test/owner_rules_guard_test.dart` is the fleet guard. `test/content_test.dart` fails when a section or entry is thin, when Arabic is missing, or when the sources and disclaimer are not there.

## Sources

- NHS: Knee replacement: https://www.nhs.uk/conditions/knee-replacement/
- NHS: Knee replacement recovery: https://www.nhs.uk/conditions/knee-replacement/recovery/
- NHS: Hip replacement recovery: https://www.nhs.uk/conditions/hip-replacement/recovery/
- NHS: DVT: https://www.nhs.uk/conditions/deep-vein-thrombosis-dvt/
- NHS: Sepsis: https://www.nhs.uk/conditions/sepsis/

## The progression engine

`lib/features/program/progression.dart` decides what the next session is from
the pain the person logged after the last one, the session before it, and their
swelling score. It returns advance, hold, step back or rest, with the reason in
their own numbers and the next thing to do, including the condition that moves
them on.

The thresholds are named constants with their source beside them. The NHS
leaflet this app follows (West Suffolk Hospital, reference 6764-1) describes the
rule in words, not figures: discomfort is expected as long as it is tolerable,
and you should ease back on severe or extreme pain. The numbers are this app's
conservative reading of that, in one place, so they can be argued with.
`test/progression_test.dart` has a test per branch, and asserts the sentence the
person reads, not only the enum.

## Status

Built, analysed and tested locally. Not uploaded to Google Play or the App Store, not signed with his keys, not published. Store copy is in `docs/store-copy.md`.
