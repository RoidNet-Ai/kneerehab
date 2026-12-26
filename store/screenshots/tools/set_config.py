# -*- coding: utf-8 -*-
"""The Knee & Hip Rehab Plan store set, frame by frame.

Every frame is a real capture from store/captures, written by the app's own
widget test (test/store_shots_test.dart) at the head named in captures_commit.
Nothing here draws an app screen: a missing capture stops the build.

`offset` and `bottom` are rows of the capture itself: the frame opens at
`offset` and stops at `bottom`, cropped with PIL before the card is built.
Both are per store and per language, and every number was measured on this
app's own captures rather than copied from another app:

  - A cut only lands where the nearest ink is at least 13 rows away, measured
    up and down from the cut row, on both edges. The test that produces those
    numbers is written up in MEASUREMENTS.md.
  - That rule is why the report screen has no frame in either store: its cards
    run from the top of the page to the bottom with no blank band between them,
    so a crop can only end inside a card. The log screen carries the numbers
    instead, which is what the store copy promises anyway.
  - The App Store card is taller than the Play one, so a screen can be
    frameable in one store and not the other. The home screen is the case here:
    at 844 dp its useful half is 1130 rows, which fills a Play card and is
    short of the 1700-row App Store floor.

The captures are seeded by the harness: sixteen days of a knee recovery with
the pain settling from six to two, the swelling coming down with it, the walk
going from ten minutes to thirty-five, the bend opening from 70 to 105 degrees,
and the first eight steps of the programme ticked.
"""

APP = {
    "name_en": "Knee & Hip Rehab Plan",
    "name_ar": "خطة تأهيل الركبة والورك",
    "palette": dict(primary="#3A6EA5", paper="#F7F8FA", accent="#2C5580", ink="#14202B"),
    "motif": "checklist",
    "captures_dir": "store/captures",
    "captures_commit": "ca8445a",
}

# One entry per frame. capture/offset/bottom take either one value or a dict
# keyed by store, and any of them can be a (en, ar) pair for the two languages.
FRAMES = [
    # The log: the form filled the way a person fills it - pain before and after
    # the session, the swelling, the walk, the bend, and what was hard - with
    # the sixteen days of history under it. App Store only: the form and the
    # first history rows are taller than a Play card.
    dict(
        capture="log",
        stores=("apple",),
        offset={"apple": (168, 168)},
        bottom={"apple": (2320, 2320)},
        cap_en="Pain, swelling and bend, recorded session by session",
        cap_ar="الألم والتورم وثني الركبة، جلسة بجلسة",
    ),
    # The programme, week by week, with the first eight steps ticked off. The
    # crop opens under the app bar and closes in the paper past the last week
    # card on the page.
    dict(
        capture="program",
        stores=("apple",),
        offset={"apple": (168, 168)},
        bottom={"apple": (2325, 2240)},
        cap_en="Twelve weeks, and the step for today",
        cap_ar="اثنا عشر أسبوعاً، وخطوة اليوم",
    ),
    # The guide's sections, each opening into what the guidance actually says.
    dict(
        capture="guide",
        stores=("apple",),
        offset={"apple": (160, 160)},
        bottom={"apple": (1864, 1862)},
        cap_en="The guidance behind every exercise, section by section",
        cap_ar="الإرشاد وراء كل تمرين، قسماً بقسم",
    ),
    # The sources and what the app is not. The disclaimer is the point of the
    # frame: a rehab app that does not say where it stops is a liability.
    dict(
        capture="about",
        stores=("apple",),
        offset={"apple": (160, 160)},
        bottom={"apple": (2340, 2160), "ipad": (2246, 2297)},
        cap_en="Where the guidance comes from, and where the app stops",
        cap_ar="من أين جاء الإرشاد، وأين يتوقف التطبيق",
    ),
    # Play carries the home screen's upper half: the week the person is in, the
    # session button, the three exercises of the day with their doses, the answer
    # to "are the sessions helping" read off the logged pain, and the week card
    # under it. The week card names the week once now, so the frame can carry it.
    dict(
        capture="home",
        stores=("play",),
        offset={"play": (160, 160)},
        bottom={"play": (1760, 1677)},
        cap_en="Today's session, and what your logged pain says",
        cap_ar="جلسة اليوم، وما يقوله الألم الذي سجّلته",
    ),
    # Play also carries the home screen's lower half: the progress through the
    # programme and the quick actions. Not the upper half: the next card's own
    # header repeats the week name, and a frame does not show a screen twice.
    dict(
        capture="home_b",
        stores=("play",),
        offset={"play": (320, 320)},
        bottom={"play": (1760, 1760)},
        cap_en="Your progress, and the guide and report one tap away",
        cap_ar="تقدمك، والدليل والتقرير على بعد لمسة",
    ),
    # One section of the guide with its first item opened, so the frame shows
    # the guidance itself, the body under it and the source it came from.
    dict(
        capture="section_open",
        stores=("play",),
        offset={"play": (160, 160)},
        bottom={"play": (1660, 1660)},
        cap_en="Every instruction with the guidance behind it",
        cap_ar="كل تعليم ومعه الإرشاد الذي جاء منه",
    ),
    # The programme's week cards and the progression decision, in Play's card.
    dict(
        capture="program",
        stores=("play",),
        offset={"play": (168, 168)},
        bottom={"play": (1600, 1545)},
        cap_en="Every week's steps, ticked as they are done",
        cap_ar="خطوات كل أسبوع تُعلَّم أولاً بأول",
    ),
    # The guide, in Play's card.
    dict(
        capture="guide",
        stores=("play",),
        offset={"play": (160, 160)},
        bottom={"play": (1770, 1760)},
        cap_en="Hip precautions, the daily set and the warning signs",
        cap_ar="احتياطات الورك والتمارين اليومية والعلامات التحذيرية",
    ),
    # The sources, in Play's card.
    dict(
        capture="about",
        stores=("play",),
        offset={"play": (160, 160)},
        bottom={"play": (1780, 1540)},
        cap_en="Built on NHS recovery guidance",
        cap_ar="مبني على إرشادات هيئة الصحة البريطانية",
    ),
    # The sources, on their own: the Play canvas is 640 dp and the about page
    # runs past it, so one frame cannot hold both the headline and the list. The
    # window opens just above the heading and closes in the paper under the last
    # URL - the page's own 32 dp bottom padding, which the capture now reaches.
    # App Store does not need it: its about frame already carries all six.
    dict(
        capture="about_sources",
        stores=("play",),
        offset={"play": (240, 250)},
        bottom={"play": (1815, 1830)},
        cap_en="Every source, with its link",
        cap_ar="كل مصدر ورابطه",
    ),
]

SEARCH = {
    # The graphic's phone is 1926 canvas rows tall, so the visible window is the
    # crop itself: opening in the paper under the app bar and closing in the
    # paper past the last history row.
    "capture": "log",
    "offset": (168, 168),
    "bottom": 2090,
    "claim_en": "One record of every session",
    "claim_ar": "سجل واحد لكل جلسة",
    "phone_top": 870,
    "headline_size": 104,
    # Apple's search-ad creative is its own size: 1290x2796, while the
    # app-store frames are drawn at whatever canvas the profile names. Taking the
    # search ad's size from the profile made it follow the renderer instead of the
    # store, so a canvas change would have moved it silently.
    "size": (1290, 2796),
}
FEATURE = {
    "device": False,
    "capture": "home_b",
    "offset": 145,
    "bottom": 1760,
    "promise_en": "Twelve weeks from the ward to the stairs",
    "promise_ar": "اثنا عشر أسبوعاً من الكرسي إلى الدرج",
    "sub_en": "A staged plan, the pain it reads, and the signs to stop for",
    "sub_ar": "خطة متدرجة، والألم الذي تقرأه، والعلامات التي تتوقف عندها",
}

# iPad crop offsets: the blank band under the app bar, in the tablet capture's own
# rows. This app crops with PIL against the capture, not with a CSS shift, so the
# number is a row in a 2064 px wide image and is used as it is measured.
IPAD_OFFSETS = {
    # Measured on the 2064 x 2752 captures from the run at 8a6b1b8: the app bar's ink
    # ends at 82 in both languages and the first card's ink starts at 136, so the crop
    # opens at 120 - inside the band, 16 rows clear of the heading above and below.
    ("ipad", "about", "ar"): 120,
    ("ipad", "about", "en"): 120,
    ("ipad", "clinic", "ar"): 120,
    ("ipad", "clinic", "en"): 120,
    ("ipad", "guide", "ar"): 120,
    ("ipad", "guide", "en"): 120,
    ("ipad", "home", "ar"): 120,
    ("ipad", "home", "en"): 120,
    ("ipad", "home_b", "ar"): 120,
    ("ipad", "home_b", "en"): 120,
    ("ipad", "log", "ar"): 120,
    ("ipad", "log", "en"): 120,
    ("ipad", "log_b", "ar"): 120,
    ("ipad", "log_b", "en"): 120,
    ("ipad", "program", "ar"): 120,
    ("ipad", "program", "en"): 120,
    ("ipad", "program_b", "ar"): 120,
    ("ipad", "program_b", "en"): 120,
}

# iPad crop bottoms, where the tablet crop has to close on a different row than the
# phone one. Measured on the 2064 x 2752 captures at the same commit as the offsets.
# ipad/en/02 opened at 120 and closed at 2325, which is inside the ink of the
# 'Straight leg raises ten, twice' row (bands: 2186-2221, 2298-2333, 2410-2445), so
# the card's own bottom edge cut the row's glyphs. 2370 sits in the blank band
# 2334-2409: 37 rows clear above, 40 below, the row above it whole.
IPAD_BOTTOMS = {
    ("ipad", "program", "en"): 2370,
}

# The unit every offset above is measured in. Two apps, two units, one name:
#
#   capture_row  the frame crops the capture with PIL, so the number is a row of
#                the capture as it was written (2064 rows wide on a tablet), and
#                it is used as measured.
#   logical_px   the card shifts the screen in CSS inside a scaled layout, so the
#                number is a logical pixel of the profile's screen width and is
#                half a capture row at ratio 2.0.
#
# This is not a style question. kneerehab's offsets were written as logical px
# from the ibsdiary habit, and a tablet frame opened 45 rows above its band, so
# the crop sliced the app bar in one language and sat in the gap in the other.
# render.py applies the offset the way this says; checks/shot_units.py in
# roidnet-workflows fails an app whose declaration and mechanism disagree.
OFFSET_UNIT = "capture_row"
