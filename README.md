# kneerehab

Twelve-week knee and hip replacement recovery programme: daily exercises, walking targets, swelling and pain log, and the signs that need the surgical team.

- Package: `com.roidnet.kneerehab`
- Name: Knee & Hip Rehab Plan / خطة تأهيل الركبة والورك
- Content: 31 guide entries in English and Arabic, 5 sections, 12 programme weeks, 5 log fields.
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

## Status

Built, analysed and tested locally. Not uploaded to Google Play or the App Store, not signed with his keys, not published. Store copy is in `docs/store-copy.md`.
