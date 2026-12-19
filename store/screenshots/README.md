# Store screenshots: Knee & Hip Rehab Plan

Every frame here is the app's own widget tree at phone size, captured by
`test/store_shots_test.dart` from a seeded twelve-week plan, and placed inside a
frame with a caption. Nothing is drawn into the image: if a capture is missing
the build stops and names the file.

## The font rule

Read the theme's `fontFamily` and `fontFamilyFallback` first, then load the real
faces under those exact names.

`lib/core/theme/app_theme.dart` asks for no Latin family, so Latin falls to
Roboto, and it applies `fontFamilyFallback: ['Noto Sans Arabic', 'Noto Naskh
Arabic']` for Arabic. The capture test therefore loads Roboto, Noto Sans Arabic,
Noto Naskh Arabic and MaterialIcons under those names through `File` and
`FontLoader`. Loading a face under its own name instead is silently useless:
Flutter keeps the family the theme asked for and falls back to boxes.

A capture taken without the right faces invents defects. An overflow measured
with box glyphs is not evidence of an overflow in the app, and must not be filed
as one.

## Build

```
flutter test test/store_shots_test.dart          # captures into store/captures
cd store/screenshots/tools && python3 render.py --out "$PWD/.."
```

`--out ../..` writes nowhere useful; use `--out "$PWD/.."`, which lands in
`store/screenshots/`.

## What a frame must show

- Both languages, every frame looked at before it ships. Arabic is where the
  defects are: direction, chevrons, progress bars, and Latin words that should
  not be on the screen.
- Nothing painted. No price, no "free", no invented rating or badge.
- A frame starts and ends in a blank band, never inside a card and never with a
  half word at the edge. Find the band from the screen itself: the app's cards
  are `#FFFFFF` against a `#F7F8FA` scaffold, so scan a capture for the rows
  that are pure white across the width to get the card bands, and for dark
  pixels to find where a heading sits inside a band. Then choose a row inside a
  real blank band and write it down. That is a description of the screen, not a
  heuristic about gaps, and the next person can check it by eye.
- `fit.py` is only a first guess at the same thing. On a row-card screen its
  bands include white space inside a card, and it cannot see a heading that sits
  in the space between two cards, so a height fitted to its gaps slices the
  heading or leaves it dangling with nothing under it. `canvas2.py` holds the
  card floor (`PROFILES[...]['floor']`): a height below it is raised, which
  moves where the frame ends, so lower the floor before trusting a small
  number.
- The set shows what the app does better than the alternatives: the session
  record and the recovery summary rather than an empty form, the guide rather
  than a settings list.

## The set

| # | Capture | Why it is in the set |
|---|---------|----------------------|
| 01 | `today` | The session itself: the start button, the three exercises with their dose, and the before/after pain line. |
| 02 | `home_week` | Six weeks of progress with the week you are in, so the plan reads as a plan. |
| 03 | `log` | The pain and swelling history, the part a physio asks for. |
| 04 | `program` | What the last session decided, and the week it put you in. |
| 05 | `report` | The recovery record as it is handed over. |
| 06 | `guide` | The questions people actually ask, before the operation. |

Skipped on purpose: the settings screen, the empty start-date form, and the
foods screen (this build carries no foods in its plan spec, so it renders
"0 foods" and an empty plate).

Play carries two frames, `home_week` and `guide`, in both languages. Play takes
a minimum of two, and this app's program screen does not fit the 9:16 card: it
needs about 1400 capture rows to run from a card boundary to the week heading,
and the card floor is 800 frame px, so the only fits either start mid-paragraph
or end on a heading with nothing under it. A third weak frame is worse than two
strong ones.

## Files

| File | What it is |
|------|------------|
| `tools/render.py` | Entry point. Builds every frame and the two graphics. |
| `tools/set_config.py` | The set: app name, palette, and one line per frame: capture, scroll offset per language, caption per language, and optionally the card height per language. Offsets are measured on this app's captures (1170 wide, three device pixels to the point), never copied from another app. |
| `tools/canvas2.py` | The frame: gradient, brand line, caption, phone card, both store profiles. Every layout number lives in `PROFILES`. |
| `tools/framelib.py` | Palette maths, the motif set, and the Arabic font faces. |
| `tools/fit.py` | Reads a capture and prints the blank bands between cards, so a frame can end in one. |
| `store/fonts/` | The faces the frame chrome uses. The app's own faces are loaded by the test. |
