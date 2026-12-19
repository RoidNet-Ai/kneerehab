# -*- coding: utf-8 -*-
"""The Knee & Hip Rehab Plan store set, frame by frame.

Every frame is a real capture from store/captures, written by the app's own
widget test (test/store_shots_test.dart). Nothing here draws an app screen: if a
capture is missing the frame cannot be built.

`offset` moves the capture up inside the card, in capture pixels (the captures
are 1170 wide, three device pixels to the point). Each number below was measured
on this app's own captures with fit.py, never copied from another app.
"""

APP = {
    "name_en": "Knee & Hip Rehab Plan",
    "name_ar": "خطة تأهيل الركبة والورك",
    "palette": dict(primary="#3A5A8C", paper="#F4F6F9", accent="#1F6F5C", ink="#171A1F"),
    "motif": "list",
    "captures_dir": "store/captures",
    "captures_commit": "cdf70be",
}

# capture, offset (en, ar), caption en, caption ar, card height (en, ar)
APPLE = [
    # The app bar is cropped: the frame prints the app's name itself, and the
    # tagline repeats what the caption already says.
    ("today", (258, 320), "A plan that adjusts to what you log",
                         "خطة تتغيّر بحسب ما تسجّلينه", (1533, 2082)),
    ("home_week", (840, 690), "Five weeks behind you, the sixth in hand",
                               "خمسة أسابيع خلفك، والسادس بين يديك", (1362, 1441)),
    ("log", (399, 351), "Pain, swelling, minutes walked, knee bend",
                       "الألم والتورم ودقائق المشي وثني الركبة", (1920, 2019)),
    ("program", (210, 207), "The plan moves when your numbers do",
                          "الخطة تتقدّم حين تتغيّر أرقامك", (1470, 1400)),
    ("guide", (360, 360), "The answers, before you need them",
                         "الأجوبة قبل أن تحتاجها", (2106, 2114)),
]

# The Play canvas is smaller, so the card is shorter and the same offsets do not
# land between cards. Each Play frame carries its own offset and height, fitted
# to the Play profile with fit.py the same way. The recovery-record screen is
# not in the set at all: it is a text dump, and the store copy should not
# promise a record it cannot show well.
PLAY = [
    # Play takes a minimum of two frames and this app's program screen fights
    # the 9:16 card at both ends: it needs about 1400 capture rows to run from a
    # card boundary to the week heading, and the card floor is 800 frame px, so
    # the only fit either starts mid-paragraph or ends on a heading with nothing
    # under it. A third weak frame is worse than two strong ones, so Play keeps
    # the two that are clean.
    ("home_week", (894, 834), "Five weeks behind you, the sixth in hand",
                               "خمسة أسابيع خلفك، والسادس بين يديك", (1127, 1124)),
    ("guide", (1144, 432), "The answers, before you need them",
                         "الأجوبة قبل أن تحتاجها", (1111, 1140)),
]

SEARCH = {
    "capture": "today",
    "claim_en": "Twelve weeks, one step at a time",
    "claim_ar": "اثنا عشر أسبوعاً، خطوة بخطوة",
    "phone_top": 1080,
    "headline_size": 124,
}

FEATURE = {
    "capture": "today",
    "promise_en": "Today's exercises, the pain before and after, and a record your physio can read.",
    "promise_ar": "تمارين اليوم، والألم قبل الجلسة وبعدها، وسجل يقرأه أخصائي العلاج الطبيعي.",
}
