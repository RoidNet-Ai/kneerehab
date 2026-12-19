# Engineering decisions

| Date | Decision | Effect |
|---|---|---|
| 2026-12-18 | One app covers both knee and hip because the recovery logic is shared and the differences are precautions, not structure. | Sections with a hip-precautions item and a knee-bend field. |
| 2026-12-18 | Progress is by function (stairs, chair, distance), not by the calendar alone. | Week steps phrased as abilities. |
| 2026-12-18 | The clot and infection signs are a separate section and a red-flag screen, not advice inside an exercise card. | Warning section and red flags. |
| 2026-12-18 | Arabic and English, RTL, Latin digits. | Strings in data/app_spec.dart. |
| 2026-12-18 | Nothing is uploaded or signed here. | Store copy in docs/store-copy.md only. |
| 2026-12-19 | A fixed plan that never changes is a PDF with buttons; the programme advances on the person's logged pain, not on the calendar. | `progression.dart`, one test per branch, reason shown with the numbers the person typed. |
| 2026-12-19 | The NHS leaflet gives pain guidance in words, not figures, so the numeric thresholds are a named conservative reading with the source beside them. | `tolerablePain`, `severePain`, `unsettledSwelling`, `riseWorthNaming`. |
| 2026-12-19 | Every branch, including rest and step back, must say what moves the person on. | Each decision carries a next step with its condition. |
| 2026-12-19 | The language switch crashed the layout at 320 dp and the log dropdown overflowed at text scale 1.3. | Own full-width row; isExpanded. |

