
import '../../data/app_spec.dart';

/// UI chrome strings. Content lives in data/content.dart; this file only holds
/// the labels the screens share. Every key must exist in both languages, and
/// the content test enforces that.
/// UI chrome strings. Content lives in data/content.dart; this file only holds
/// the labels the screens share. Every key must exist in both languages, and
/// the content test enforces that.
const Map<String, Map<String, String>> uiStrings = {
  'app_language': {'en': 'Language', 'ar': 'اللغة'},
  'english': {'en': 'English', 'ar': 'الإنجليزية'},
  'arabic': {'en': 'Arabic', 'ar': 'العربية'},
  'home': {'en': 'Home', 'ar': 'الرئيسية'},
  'today': {'en': 'Today', 'ar': 'اليوم'},
  'programme': {'en': 'Program', 'ar': 'البرنامج'},
  'log': {'en': 'Log', 'ar': 'السجل'},
  'guide': {'en': 'Guide', 'ar': 'الدليل'},
  'settings': {'en': 'Settings', 'ar': 'الإعدادات'},
  'about': {'en': 'About and sources', 'ar': 'عن التطبيق والمصادر'},
  'sources': {'en': 'Sources', 'ar': 'المصادر'},
  'disclaimer': {'en': 'Important', 'ar': 'تنبيه مهم'},
  'start_here': {'en': 'Start here', 'ar': 'ابدأ من هنا'},
  'your_progress': {'en': 'Your progress', 'ar': 'تقدمك'},
  'example_title': {'en': 'This is an example', 'ar': 'هذا مثال'},
  'example_body': {
    'en': 'The screen is showing sample entries so you can see how it works. They are not your records and nothing was saved.',
    'ar': 'الشاشة تعرض مدخلات تجريبية لترى كيف تعمل. ليست سجلاتك ولم يُحفظ منها شيء.',
  },
  'example_clear': {'en': 'Clear the example', 'ar': 'امسح المثال'},
  'week_n': {'en': 'Week', 'ar': 'الأسبوع'},
  'day_n': {'en': 'Day', 'ar': 'اليوم'},
  'mark_done': {'en': 'Mark done', 'ar': 'تم'},
  'done': {'en': 'Done', 'ar': 'منجز'},
  'not_started': {'en': 'Not started', 'ar': 'لم يبدأ'},
  'add_entry': {'en': 'Add entry', 'ar': 'أضف تسجيلاً'},
  'save': {'en': 'Save', 'ar': 'حفظ'},
  'cancel': {'en': 'Cancel', 'ar': 'إلغاء'},
  'delete': {'en': 'Delete', 'ar': 'حذف'},
  'history': {'en': 'History', 'ar': 'السجل'},
  'no_entries': {'en': 'Nothing recorded yet.', 'ar': 'لا توجد تسجيلات بعد.'},
  'stats': {'en': 'Summary', 'ar': 'الملخص'},
  'share_report': {'en': 'Share summary', 'ar': 'شارك الملخص'},
  'reset': {'en': 'Reset all data', 'ar': 'حذف كل البيانات'},
  'reset_confirm': {
    'en': 'Delete every entry and all progress on this device?',
    'ar': 'حذف كل التسجيلات والتقدم على هذا الجهاز؟'
  },
  'reset_done': {'en': 'All data deleted.', 'ar': 'تم حذف كل البيانات.'},
  'offline_note': {
    'en': 'Works offline. No account and no cloud: your entries stay on this phone.',
    'ar': 'يعمل دون إنترنت. بلا حساب وبلا سحابة: تسجيلاتك تبقى على هذا الهاتف.'
  },
  'open_source': {'en': 'Open source', 'ar': 'افتح المصدر'},
  'entries': {'en': 'entries', 'ar': 'تسجيلات'},
  // A section's rows are list items, not logged records. The two are different
  // words in Arabic - تسجيلات for what the diary holds, عناصر for what a list
  // holds - and a guide section is the second.
  'items': {'en': 'items', 'ar': 'عناصر'},
  'completed': {'en': 'completed', 'ar': 'مكتمل'},
  'read_more': {'en': 'Read more', 'ar': 'اقرأ المزيد'},
  'read_less': {'en': 'Read less', 'ar': 'أقل'},
  'search': {'en': 'Search', 'ar': 'بحث'},
  'nothing_found': {'en': 'Nothing matches that search.', 'ar': 'لا نتائج مطابقة.'},
  'step': {'en': 'Step', 'ar': 'الخطوة'},
  'notes': {'en': 'Notes', 'ar': 'ملاحظات'},
  'optional': {'en': 'optional', 'ar': 'اختياري'},
  'required': {'en': 'required', 'ar': 'مطلوب'},
  'saved': {'en': 'Saved.', 'ar': 'تم الحفظ.'},
  'red_flags': {'en': 'When to get help now', 'ar': 'متى تطلب المساعدة فوراً'},
  'quick_actions': {'en': 'Quick actions', 'ar': 'إجراءات سريعة'},
  'week_of': {'en': 'Week of', 'ar': 'أسبوع'},
  'streak': {'en': 'Days recorded', 'ar': 'أيام مسجلة'},
  'contact': {'en': 'Contact the developer', 'ar': 'تواصل مع المطور'},
  'understood': {'en': 'I understand', 'ar': 'فهمت'},
  'average': {'en': 'average', 'ar': 'المتوسط'},
  'steps_word': {'en': 'steps', 'ar': 'خطوة'},
  'pick_date': {'en': 'Set the start date', 'ar': 'حدد تاريخ البداية'},
  'of_word': {'en': 'of', 'ar': 'من'},
  'pro_title': {'en': 'Pro', 'ar': 'برو'},
  'pro_body': {
    'en': 'No ads, and the appointment sheet.',
    'ar': 'بلا إعلانات، ومعها ورقة الموعد.'
  },
  'pro_no_ads': {'en': 'No ads anywhere in the app', 'ar': 'بلا إعلانات في التطبيق'},
  'pro_sheet': {
    'en': 'The appointment sheet: your record on one page',
    'ar': 'ورقة الموعد: سجلك في صفحة واحدة'
  },
  'pro_open': {'en': 'See what Pro adds', 'ar': 'اعرف ما تضيفه برو'},
  'pro_active': {'en': 'Pro is on', 'ar': 'برو مفعّلة'},
  'pro_restore': {'en': 'Restore a purchase', 'ar': 'استعادة عملية شراء'},
  'pro_unavailable': {
    'en': 'Buying is not available in this build yet. Everything you have logged still works, and nothing is charged.',
    'ar': 'الشراء غير متاح في هذه النسخة بعد. كل ما سجلته يعمل، ولا يُخصم شيء.'
  },
  'pro_thanks': {'en': 'Pro is on. Thank you.', 'ar': 'تم تشغيل برو. شكراً لك.'},
  'not_now': {'en': 'Not now', 'ar': 'ليس الآن'},
  'exit_again': {'en': 'Press back again to exit', 'ar': 'اضغط مرة ثانية للخروج'},
  'discount_title': {'en': 'Special offer', 'ar': 'عرض خاص'},
  'discount_body': {
    'en': 'A lower price for Pro, for a short time.',
    'ar': 'سعر أقل للنسخة الكاملة، لفترة قصيرة.'
  },
  'watch_video': {
    'en': 'Watch a video: open the sheet once',
    'ar': 'شاهد فيديو: افتح الورقة مرة واحدة'
  },
  'watch_video_body': {
    'en': 'Watch a short video to open the appointment sheet one time, free.',
    'ar': 'شاهد فيديو قصيراً لفتح ورقة الموعد مرة واحدة مجاناً.'
  },
  'reward_thanks': {
    'en': 'The sheet is open for one view. Thank you.',
    'ar': 'الورقة مفتوحة لعرض واحد. شكراً لك.'
  },
  'reward_failed': {
    'en': 'The video is not ready. Try again in a moment.',
    'ar': 'الفيديو غير جاهز الآن. حاول بعد قليل.'
  },
  'restore_purchases': {'en': 'Restore purchases', 'ar': 'استعادة المشتريات'},
  'email_support': {'en': 'Email support', 'ar': 'مراسلة الدعم بالبريد'},
  'whatsapp': {'en': 'WhatsApp', 'ar': 'واتساب'},
  'privacy_policy': {'en': 'Privacy policy', 'ar': 'سياسة الخصوصية'},
  'terms_of_use': {'en': 'Terms of use', 'ar': 'شروط الاستخدام'},
  'rate_app': {'en': 'Rate the app', 'ar': 'قيّم التطبيق'},
  'sheet_title': {'en': 'Appointment sheet', 'ar': 'ورقة الموعد'},
  'sheet_tile_body': {
    'en': 'Your record gathered into one page to read out or hand over',
    'ar': 'سجلك مجموعة في صفحة واحدة لتقرأها أو تسلّمها'
  },
  'sheet_prepared': {'en': 'Prepared', 'ar': 'أُعدّت في'},
  'sheet_medicines': {'en': 'Medicines and their rules', 'ar': 'الأدوية وقواعدها'},
  'sheet_record': {'en': 'Record', 'ar': 'السجل'},
  'sheet_ask': {'en': 'Worth raising in the appointment', 'ar': 'جدير بالذكر في الموعد'},
  // The promise in this screen is the log's, and it is kept by a test:
  // free_log_promise_test.dart fails if the log screen is ever put behind
  // Billing.isPro. The log is free by promise, not by accident, and the
  // appointment sheet is the only screen the purchase opens. If that changes,
  // this copy has to change in the same commit.
  // The Arabic said the sheet's name again under the app bar that already
  // carries it: "ورقة الموعد" over "ورقة الموعد جزء من برو". The English reads
  // as a sentence because it has an article to lean on; Arabic does not, so
  // the name repeated verbatim. "هذه الورقة" points at it instead of naming it
  // a second time, and still says which sheet is meant.
  'sheet_locked_title': {
    'en': 'The appointment sheet is part of Pro',
    'ar': 'هذه الورقة جزء من برو'
  },
  'sheet_locked_body': {
    'en': 'Everything you have logged stays free and stays on this phone. The sheet takes that record and lays it out for a consultation: dates, values, medicines and the questions worth asking.',
    'ar': 'كل ما سجلته يبقى مجاناً ويبقى على هذا الهاتف. الورقة تأخذ هذا السجل وترتبه لموعد طبي: التواريخ والقيم والأدوية والأسئلة الجديرة بالطرح.'
  },
  'ads_note': {
    'en': 'The free version shows ads. They are non-personalised: no profile, no tracking, and nothing you log is sent with them.',
    'ar': 'النسخة المجانية تعرض إعلانات غير مخصصة: بلا ملف تعريفي وبلا تتبع، ولا يُرسل معها أي شيء تسجله.'
  },
  'deleted': {'en': 'Entry deleted.', 'ar': 'حُذف السجل.'},
  'undo': {'en': 'Undo', 'ar': 'تراجع'},
};

/// The voice of the app comes from the spec, not from a startup call, so a
/// screen rendered in isolation (a capture, a test) cannot fall back to the
/// masculine chrome. An app that says ابدئي in a paragraph and ابدأ on the
/// button reads as two authors.
String t(String key, String lang) {
  if (lang == 'ar' && spec.feminine) {
    // The feminine twins live in the app's spec, not in the shared table: a
    // table every app carries should hold no register that only two of them use.
    final local = spec.strings['${key}_f'];
    if (local != null && local.length > 1 && local[1].isNotEmpty) return local[1];
    final gendered = uiStrings['${key}_f'];
    if (gendered != null) return gendered['ar'] ?? key;
  }
  final row = uiStrings[key];
  if (row == null) return key;
  return row[lang] ?? row['en'] ?? key;
}