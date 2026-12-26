# Frame reads

One line per committed frame: path, who read it, the date, a one-word verdict, and the reason
where the verdict is not clean. A frame with no line here is UNREAD, not passed.

Verdicts: **clean** (both bands whole: the card's first row of text is whole and its last row is
whole with the surface closing), **continuing** (both bands whole, the surface running past the
bottom edge - a legitimate end, rule 15), **sliced** (a row, glyph or control with its bottom or
top taken off - a defect), **unread**.

Why this set is here at all: it was outside the thirteen repos the lane started with. The frames
were in the tree and no record existed, so main brought the repo in on 26 Dec 09:01 - the standard
applies to every set, not to a list. Nothing about the frames changed for this read; only the
reading did.

Coverage: the two bands named in the `read` column, cut from the committed png and shown as a crop
scaled to 860px wide (0.65x for a phone frame, 0.42x for iPad) - enough to see a glyph or a control
with its edge taken off, not a 1:1 pixel read. The band between them was not read frame by frame;
it is app content between the composer's headline and the card's last row, and the gate measures
its size. A frame is clean *of the bands read*, which is what the column is for, so a later reader
can audit the claim rather than trust it.

Read against the committed files at e642db1 (main, 26 Dec 09:03).

| frame | reader | date | read | verdict | note |
|---|---|---|---|---|---|
| app-store/ar/01.png | Instinct Agent | 2026-12-26 | card top 200px + card bottom 200px | clean | 'حفظ' button whole, card closes above the edge |
| app-store/ar/02.png | Instinct Agent | 2026-12-26 | card top 200px + card bottom 200px | clean | card closes above the edge |
| app-store/ar/03.png | Instinct Agent | 2026-12-26 | card top 200px + card bottom 200px | clean | canvas to the edge, content ends above it |
| app-store/ar/04.png | Instinct Agent | 2026-12-26 | card top 200px + card bottom 200px | clean | card's bottom edge closes 40px above the frame edge |
| app-store/en/01.png | Instinct Agent | 2026-12-26 | card top 200px + card bottom 200px | clean | 'Save' button whole, card closes above the edge |
| app-store/en/02.png | Instinct Agent | 2026-12-26 | card top 200px + card bottom 200px | clean | 'Elevate and ice after every session' whole, card closes |
| app-store/en/03.png | Instinct Agent | 2026-12-26 | card top 200px + card bottom 200px | clean | canvas to the edge, content ends above it |
| app-store/en/04.png | Instinct Agent | 2026-12-26 | card top 200px + card bottom 200px | clean | NHS card and its URL whole ('replacement/' wraps but is whole), card closes |
| google-play/ar/01.png | Instinct Agent | 2026-12-26 | card top 200px + card bottom 200px | clean | quote row whole, card closes above the edge |
| google-play/ar/02.png | Instinct Agent | 2026-12-26 | card top 200px + card bottom 200px | clean | canvas to the edge, content ends above it |
| google-play/ar/03.png | Instinct Agent | 2026-12-26 | card top 200px + card bottom 200px | clean | card closes above the edge |
| google-play/ar/04.png | Instinct Agent | 2026-12-26 | card top 200px + card bottom 200px | clean | canvas to the edge, content ends above it |
| google-play/ar/05.png | Instinct Agent | 2026-12-26 | card top 200px + card bottom 200px | clean | '6 عناصر' whole, card closes |
| google-play/ar/06.png | Instinct Agent | 2026-12-26 | card top 200px + card bottom 200px | clean | canvas to the edge, content ends above it |
| google-play/ar/07.png | Instinct Agent | 2026-12-26 | card top 200px + card bottom 200px | clean | NHS card and URL whole, card closes |
| google-play/en/01.png | Instinct Agent | 2026-12-26 | card top 200px + card bottom 200px | continuing | paragraph ends on 'impression.' whole; card runs past the bottom edge |
| google-play/en/02.png | Instinct Agent | 2026-12-26 | card top 200px + card bottom 200px | clean | card closes above the edge |
| google-play/en/03.png | Instinct Agent | 2026-12-26 | card top 200px + card bottom 200px | clean | card closes above the edge |
| google-play/en/04.png | Instinct Agent | 2026-12-26 | card top 200px + card bottom 200px | clean | canvas to the edge, content ends above it |
| google-play/en/05.png | Instinct Agent | 2026-12-26 | card top 200px + card bottom 200px | continuing | 'Arrange the first two weeks of help' whole; card runs past the bottom edge |
| google-play/en/06.png | Instinct Agent | 2026-12-26 | card top 200px + card bottom 200px | continuing | 'Contact the developer / RoidNet' whole; card runs past the bottom edge |
| google-play/en/07.png | Instinct Agent | 2026-12-26 | card top 200px + card bottom 200px | clean | NHS Sepsis card and URL whole, card closes |
| ipad/ar/01.png | Instinct Agent | 2026-12-26 | card top 420px + card bottom 200px | clean | log row whole ('18 ديسمبر 2026 ... 98'), card closes |
| ipad/ar/02.png | Instinct Agent | 2026-12-26 | card top 420px + card bottom 200px | clean | checkbox row whole, card closes above the edge |
| ipad/ar/03.png | Instinct Agent | 2026-12-26 | card top 420px + card bottom 200px | clean | canvas to the edge, content ends above it |
| ipad/ar/04.png | Instinct Agent | 2026-12-26 | card top 420px + card bottom 200px | clean | card closes above the edge |
| ipad/en/01.png | Instinct Agent | 2026-12-26 | card top 420px + card bottom 200px | clean | log row whole ('18 December 2026 ... Knee bend: 98'), card closes |
| ipad/en/02.png | Instinct Agent | 2026-12-26 | card top 420px + card bottom 200px | clean | re-shot at a crop bottom of 2370: the 'Straight leg raises ten, twice' row is whole with 37 rows of paper under it and the card closes 28px above the frame edge |
| ipad/en/03.png | Instinct Agent | 2026-12-26 | card top 420px + card bottom 200px | clean | canvas to the edge, content ends above it |
| ipad/en/04.png | Instinct Agent | 2026-12-26 | card top 420px + card bottom 200px | clean | card closes above the edge |

Counts: 30 frames, 30 read, 27 clean, 3 continuing, 0 sliced, 0 unread.

The frame that was sliced, and what closed it: ipad/en/02 ended inside a card whose own bottom border
sat 63px above the frame edge, with the last row's glyphs cut by that border - the card's bottom was
the row at y=2689 of 2752 and the row's ink ran to within 2px of it. Measured on the capture, the
cause was the crop's bottom: 2325 landed inside the ink band 2298-2333 (bands above it: 2186-2221 and
2410-2445), so the crop itself ended mid-row and the card was sized to the crop.

Closed with a tablet-only bottom rather than a hand-cut: IPAD_BOTTOMS in set_config, and render.py now
applies it the way it already applied IPAD_OFFSETS. The crop closes at 2370, in the blank band
2334-2409 - 37 rows clear above, 40 below - so the row above it is whole. The card is 1744 tall
against a cap of 1820 and ends 28px above the frame's bottom edge. Re-read after the re-shoot: top band
unchanged (app name whole above the card); bottom band shows the checklist row whole with paper under
it and the card closing inside the canvas.
