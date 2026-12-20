# How the cuts in this set were measured

Every frame in this set is a crop of a real capture, taken at the commit named in
`set_config.py` (`captures_commit`). Nothing is drawn into a screen.

## The rule a cut has to pass

A cut is a row of the capture. It is allowed only where two things hold: the
nearest ink is at least **13 rows away, above and below**, and the band the cut
sits in holds **nothing but paper**.

The second half is not redundant, and this app is why. The paper is `#F7F8FA`;
a card, a pale grey strip and the surface under the app bar are all close to it
but not it. A test that asks "is this row blank" answers yes for a row that is
uniformly grey, so a cut placed there passes the ink rule and still lands inside
the bottom edge of the card above, which is how the first version of this set
cut a checkbox in half at the top of the Play home frame. The band is paper only
when at least 99.5% of the row is within 6 of `#F7F8FA`.

Thirteen, not twelve: a row of ink 12 rows from the cut edge is "ink within 12
rows", which the rule rejects. So the test needs a blank band of at least 25 rows
to have any cut at all, and 26 to have one with room on both sides.

Arabic needs this test as much as English, and for a reason that does not show up
in English: an Arabic line's ink has blank rows *inside* it, between the dots and
the letter bodies above and below the baseline. A band finder that only asks "is
this row blank" will happily report a gap in the middle of a line of Arabic, and
a cut placed there slices the line.

## Where the numbers came from

For each capture, every row was classified paper or not paper, and the paper runs
of 26 rows or more were listed. A frame's `offset` and `bottom` were then chosen
as two rows inside those runs, with the distance to the nearest ink checked on
both sides. The capture is 1170 px wide; the App Store card shows 1158 px of it
and the Play card 984 px, so a crop of `h` rows becomes a card of `h * 0.99` (App
Store) or `h * 0.841` (Play) canvas rows.

Two canvas limits decide whether a crop is usable at all:

| store | card floor | card cap | tallest crop that does not clip |
| ----- | ---------- | -------- | ------------------------------- |
| App Store 1290x2796 | 1700 | 2166 | 2158 rows (phone top 660) |
| Play 1080x1920 | 980 | 1405 | 1641 rows (phone top 540) |

A crop taller than that last column runs past the bottom of the canvas, and the
part that gets clipped is the bottom cut: the frame then shows a row the cut was
supposed to keep out.

## What the screens forced

- **The report screen has no frame in either store.** Its cards run from under
  the app bar to the end of the page with no paper band between them: the first
  clean band on a 1900 dp surface is at row 4140, and the shortest App Store card
  needs 1700 rows above its bottom cut. The log screen carries the numbers
  instead, which is what the store copy promises anyway.
- **The home screen has no App Store frame.** At 844 dp the largest clean crop of
  its upper half is 1480 rows, short of the 1700-row App Store floor, so Play
  carries it and App Store starts at the log.
- **The week card under the session card used to name the week twice**
  (`Week 6 · Week 6: the review`). The header prefixed the number to a title that
  already opened with the week; it prints the title alone now, which is what lets
  the Play home frame end in the paper under the session card.
- **The clinic sheet is not in the set.** It renders as the Pro lock - "this
  sheet is part of Pro" with an upgrade button - and its copy carries the word
  مجاناً. A locked teaser is not the app doing its job, and the no-free rule
  applies to a frame as much as to a description.
- **The guide's section page is captured with its first item opened.** Collapsed,
  it is a list of titles and nothing else; opened, the frame carries the body and
  the source under it.

## Frame by frame

Rows are capture rows; `(en, ar)` where the two languages differ.

| # | store | capture | offset | bottom | rows | nearest ink at the cuts |
| - | ----- | ------- | ------ | ------ | ---- | ----------------------- |
| 1 | apple | log     | 168 | 2320 | 2152 | 49 above, 37 below (ar 43/41) |
| 2 | apple | program | 168 | 2325 / 2240 | 2157 / 2072 | 49 / 33 above, 26 / 21 below |
| 3 | apple | guide   | 160 | 1864 / 1862 | 1704 / 1702 | 54 / 35 above, 13 / 15 below |
| 4 | apple | about   | 160 | 2200 / 2250 | 2040 / 2090 | 54 / 34 above, 54 / 55 below |
| 1 | play  | home    | 160 | 1640 | 1480 | 41 / 35 above, 21 / 26 below |
| 2 | play  | home_b  | 320 | 1760 | 1440 | 23 above, 36 / 27 below |
| 3 | play  | section_open | 160 | 1660 | 1500 | 41 / 35 above, paper to the end |
| 4 | play  | program | 168 | 1600 / 1545 | 1432 / 1377 | 49 / 33 above, 25 / 26 below |
| 5 | play  | guide   | 160 | 1770 / 1760 | 1610 / 1600 | 54 / 35 above, 26 / 40 below |
| 6 | play  | about   | 160 | 1780 / 1600 | 1620 / 1440 | 54 / 34 above, 39 / 33 below |

Every one of the twenty frames was opened and looked at after it was built, in
both languages, and the Arabic ones were read right to left for the caption, the
app bar and the order of the rows.
