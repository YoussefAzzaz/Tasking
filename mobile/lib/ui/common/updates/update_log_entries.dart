import 'package:flutter/material.dart';

class UpdateCategory {
  final IconData icon;
  final Color color;
  final String titleEn;
  final String titleAr;
  final List<UpdateLogItem> items;

  const UpdateCategory({
    required this.icon,
    required this.color,
    required this.titleEn,
    required this.titleAr,
    required this.items,
  });
}

class UpdateLogItem {
  final String titleEn;
  final String titleAr;
  final String descEn;
  final String descAr;

  const UpdateLogItem({
    required this.titleEn,
    required this.titleAr,
    required this.descEn,
    required this.descAr,
  });
}

const List<UpdateCategory> axisUpdateLogCategories = [
  UpdateCategory(
    icon: Icons.tour_rounded,
    color: Color(0xFF0EA5E9),
    titleEn: 'First-Run Onboarding Tour & Home Widget Guide (v1.3.7)',
    titleAr: 'جولة البدء السريعة ودليل ودجات الشاشة الرئيسية (v1.3.7)',
    items: [
      UpdateLogItem(
        titleEn: 'Essential 5-Step Product Tour (Once-Only & Skippable)',
        titleAr: 'جولة تطبيق من 5 خطوات أساسية (مرة واحدة وقابلة للتخطي)',
        descEn: 'Added an adaptive mobile & desktop onboarding tour for new and existing users explaining core planning, calendar, Adhan/Qibla, habits, focus, notes, companions, and all three Android home screen widgets.',
        descAr: 'إضافة جولة تعريفية متجاوبة للجوال وسطح المكتب للمستخدمين الجدد والحاليين تشرح الأساسيات والأذان والقبلة والعادات والتركيز والملاحظات وودجات الشاشة الرئيسية الثلاث.',
      ),
      UpdateLogItem(
        titleEn: 'Inline Language Switcher, Adhan Check & Settings Replay',
        titleAr: 'مبدّل اللغة الفوري، فحص أذونات الأذان وإعادة الجولة من الإعدادات',
        descEn: 'Switch between English and Arabic (RTL) on step one, run an optional Android Adhan readiness check on the final step, skip anytime, and replay later from App Tour in Me or Profile & Settings.',
        descAr: 'إمكانية تبديل العربية والإنجليزية مباشرة في الخطوة الأولى، وفحص أذونات الأذان في الخطوة الأخيرة، والتخطي في أي وقت، وإعادة الجولة لاحقًا من حسابي أو الإعدادات.',
      ),
    ],
  ),
  UpdateCategory(
    icon: Icons.dashboard_customize_rounded,
    color: Color(0xFF4EDEA3),
    titleEn: 'Desktop Responsiveness, Animated Sidebar & Compact Task Form (v1.3.6)',
    titleAr: 'استجابة سطح المكتب، القائمة الجانبية المتحركة ونموذج المهام المدمج (v1.3.6)',
    items: [
      UpdateLogItem(
        titleEn: 'Animated Desktop Sidebar Hide & Show Toggle (Ctrl+B)',
        titleAr: 'زر إخفاء وإظهار القائمة الجانبية بحركة انسيابية (Ctrl+B)',
        descEn: 'Added a hide/show sidebar button in the desktop titlebar (plus Ctrl+B shortcut) with smooth slide and fade animation in both English LTR and Arabic RTL, freeing up extra workspace width on smaller windows.',
        descAr: 'إضافة زر لإخفاء وإظهار القائمة الجانبية في الشريط العلوي مع اختصار Ctrl+B وحركة انزلاق وتلاشي سلسة باللغتين العربية والإنجليزية لتوسيع مساحة العمل عند تصغير النافذة.',
      ),
      UpdateLogItem(
        titleEn: 'Responsive Desktop Daily Habits & Prayer Screen',
        titleAr: 'شاشة العادات والصلوات اليومية المتجاوبة على سطح المكتب',
        descEn: 'Habit rows now adapt automatically into a clean two-line layout when the window shrinks so habit names stay readable and never get cramped, while the Prayer & Habits panels and stat cards reflow cleanly on narrow widths.',
        descAr: 'تكيّف صفوف العادات تلقائياً إلى تخطيط من سطرين عند تصغير النافذة لتبقى أسماء العادات واضحة وغير مضغوطة، مع إعادة ترتيب البطاقات والإحصائيات بسلاسة.',
      ),
      UpdateLogItem(
        titleEn: 'Adaptive Multi-Breakpoint Journal Vault',
        titleAr: 'خزينة اليوميات والملاحظات المتجاوبة مع حجم النافذة',
        descEn: 'Journal Vault now transitions smoothly from 3 panes on wide screens to 2 panes (Vault + Editor/Preview switcher) on medium widths and a single-pane Vault/Editor/Preview switcher on compact windows, with wrapping header actions.',
        descAr: 'تتحول خزينة اليوميات تلقائياً من 3 أعمدة على الشاشات الواسعة إلى عمودين مع تبديل المحرر والمعاينة على الشاشات المتوسطة، أو عرض موحد بالتبديل بين الخزينة والمحرر والمعاينة على النوافذ الصغيرة.',
      ),
      UpdateLogItem(
        titleEn: 'Profile Achievements Double Scrollbar Fix & Responsive Grid',
        titleAr: 'إصلاح شريط التمرير المزدوج وتجاوب أوسمة الإنجازات في الملف الشخصي',
        descEn: 'Eliminated the duplicate vertical scrollbar inside Operator Mastery Badges, made the badge grid adapt cleanly between 1, 2, and 3 columns, and reflowed Profile & Settings to a single column on narrow windows.',
        descAr: 'إزالة شريط التمرير المزدوج داخل بطاقة أوسمة الإتقان، وتكييف شبكة الأوسمة تلقائياً بين عمود وعمودين و3 أعمدة مع تخطيط مرن لصفحة الملف الشخصي.',
      ),
      UpdateLogItem(
        titleEn: 'Responsive Main Screen Daily Journal & Command Deck',
        titleAr: 'بطاقة اليوميات اليومية ولوحة القيادة المتجاوبة في الشاشة الرئيسية',
        descEn: 'Refactored DailyJournalCard with a 2x2 mood grid on compact widths, wrapping metrics, and stacked action buttons, and made Command Deck panes reflow cleanly instead of squeezing side-by-side cards.',
        descAr: 'إعادة تصميم بطاقة اليوميات اليومية بشبكة مزاج 2×2 على الأحجام الصغيرة وتنسيق مرن للأزرار والمؤشرات مع إعادة ترتيب لوحة القيادة بسلاسة.',
      ),
      UpdateLogItem(
        titleEn: 'Compact Task Form: Side-by-Side Duration/Repeat & Project/Tags Pickers',
        titleAr: 'نموذج المهام المدمج: المدة والتكرار والمشروع والوسوم جنباً إلى جنب',
        descEn: 'Placed Task Duration and Repeat Schedule side by side on both mobile and desktop, and unified Project and Tags selection into clean side-by-side picker buttons with instant search dialogs on desktop.',
        descAr: 'وضع مدة المهمة وجدول التكرار جنباً إلى جنب على الجوال وسطح المكتب، وتوحيد اختيار المشروع والوسوم بأزرار متجاورة تفتح نوافذ بحث فوري مريحة.',
      ),
    ],
  ),
  UpdateCategory(
    icon: Icons.event_repeat_rounded,
    color: Color(0xFF0EA5E9),
    titleEn: 'Task Form, Bounded Recurrence, Calendar & Adhan (v1.3.5)',
    titleAr: 'نموذج المهام، التكرار المحدود، التقويم والأذان (v1.3.5)',
    items: [
      UpdateLogItem(
        titleEn: 'Live Project & Tag Search + Side-by-Side Mobile Picker Buttons',
        titleAr: 'بحث فوري للمشاريع والوسوم وأزرار اختيار متجاورة للجوال',
        descEn: 'Fixed real-time project and tag search filtering in the task form, replaced mobile project/tag text fields with side-by-side picker buttons that update to show your selection, and added keyboard-safe picker sheets so options never hide behind the keyboard.',
        descAr: 'إصلاح البحث الفوري للمشاريع والوسوم، تحويل حقلي المشروع والوسوم في الجوال إلى زرين متجاورين يعرضان خيارك المختار، مع قوائم اختيار تبقى ظاهرة بالكامل فوق لوحة المفاتيح.',
      ),
      UpdateLogItem(
        titleEn: 'Redesigned Due Time Picker & Clean Task Duration Selector',
        titleAr: 'منتقي وقت استحقاق مطور ومحدد مدة أنظف للمهام',
        descEn: 'Moved Due Time right beside Due Date, removed redundant Today/Tomorrow/In 3 Days chips and inline duration preset clutter, and added a robust AXIS time picker (steppers, AM/PM, ±15m nudges, quarter-hour snaps, and quick time slots).',
        descAr: 'وضع وقت الاستحقاق بجانب تاريخ الاستحقاق وإزالة اختصارات التاريخ وأزرار المدة المكررة من النموذج، مع منتقي وقت دقيق (أزرار ساعة/دقيقة، ص/م، تعديل ±15 د، وأوقات سريعة).',
      ),
      UpdateLogItem(
        titleEn: 'Daily & Bounded Weekly Repeating Tasks (Start & End Dates)',
        titleAr: 'مهام متكررة يومياً وأسبوعياً بتاريخ بداية ونهاية محدد',
        descEn: 'Added Daily repeat mode alongside Weekly, plus Start Date and End Date (UNTIL) period controls so semester sessions or timed routines automatically end on their final date.',
        descAr: 'إضافة خيار التكرار اليومي بجانب الأسبوعي مع تحديد تاريخ البداية والنهاية لتتوقف المهام والجلسات تلقائياً عند انتهاء الفترة المحددة.',
      ),
      UpdateLogItem(
        titleEn: 'Spacious Mobile Calendar (Zoom + Concurrent Lanes) & Cleaner Preview',
        titleAr: 'تقويم جوال أوسع بتكبير وتنظيم التداخل وتنظيف معاينة المهام',
        descEn: 'Doubled mobile calendar hourly spacing (120px/hr with 1x/1.5x/2x zoom), added :30/quarter-hour guides and side-by-side lane placement so tasks sit cleanly at their exact time, and removed redundant top Share/Edit buttons next to Close in task previews.',
        descAr: 'توسيع المسافات بين الساعات في تقويم الجوال مع خيارات تكبير 1x/1.5x/2x وعرض المهام المتداخلة جنباً إلى جنب في وقتها الدقيق، وإزالة أزرار المشاركة والتعديل المكررة أعلى معاينة المهمة.',
      ),
      UpdateLogItem(
        titleEn: 'Automatic Desktop Self-Update & Relaunch (Linux & Windows)',
        titleAr: 'تحديث تلقائي وإعادة تشغيل لنسخة سطح المكتب (لينكس وويندوز)',
        descEn: 'Linux (.tar.gz) and Windows (.zip) updates now automatically verify, extract, swap the app bundle with rollback protection, and relaunch AXIS with zero manual extraction.',
        descAr: 'أصبحت تحديثات لينكس وويندوز تستخرج الحزمة وتتحقق منها وتثبتها تلقائياً مع حماية الاسترجاع وإعادة تشغيل التطبيق دون الحاجة لفك الضغط يدوياً.',
      ),
      UpdateLogItem(
        titleEn: 'Max-Volume Native Adhan, Multi-Stage Fajr Challenge & Consistency Polish',
        titleAr: 'أذان بأعلى صوت، تحدي فجر متعدد المراحل، وتحسينات الاستمرارية',
        descEn: 'Added native Android USAGE_ALARM audio playback with volume watchdog and loudness boost, fixed Arabic locale PM prayer parsing, upgraded Fajr dismissal to a 3-round math + 4-second hold protocol with awake follow-up, and refined Streak labels to Consistency.',
        descAr: 'تحسين تشغيل الأذان الأصلي بأعلى مستوى صوت وثبات عبر الصلوات الخمس وإصلاح قراءة أوقات المساء بالعربية، وترقية تحدي الفجر إلى 3 جولات حسابية مع ضغط مطوّل لمدة 4 ثوانٍ وتنبيه متابعة.',
      ),
    ],
  ),
  UpdateCategory(
    icon: Icons.security_rounded,
    color: Color(0xFF6366F1),
    titleEn: 'Security Hardening, Offline Fonts, Adhan & Stability (v1.3.4)',
    titleAr: 'تعزيز الأمان، الخطوط دون إنترنت، الأذان والاستقرار (v1.3.4)',
    items: [
      UpdateLogItem(
        titleEn: 'Hardware-Backed Vault, SHA-256 OTA Checksums & RLS Hardening',
        titleAr: 'خزنة مفاتيح محمية بالعتاد والتحقق من التحديثات بـ SHA-256',
        descEn: 'Replaced static credential vault keys with per-device Android Keystore/0600 keys, enforced SHA256SUMS.txt & trusted HTTPS checks on OTA updates, and hardened release route guards.',
        descAr: 'استبدال مفاتيح التشفير الثابتة بمفاتيح مخصصة لكل جهاز عبر Android Keystore، وإضافة التحقق من بصمة SHA-256 لجميع حزم التحديثات.',
      ),
      UpdateLogItem(
        titleEn: 'Boosted & Unified 5-Prayer Adhan + Reboot Alarm Recovery',
        titleAr: 'رفع صوت الأذان وتوحيده عبر الصلوات الخمس واستعادته بعد إعادة التشغيل',
        descEn: 'Normalized and amplified all bundled Adhan tracks evenly across Fajr, Dhuhr, Asr, Maghrib, and Isha, fixed lock-screen wake flag leaks, and persisted exact alarms across reboots.',
        descAr: 'توحيد وتقوية مستوى صوت الأذان لجميع الصلوات الخمس، منع بقاء الشاشة قيد التشغيل عند الفتح العادي، واستعادة منبهات الصلاة تلقائياً بعد إعادة تشغيل الجهاز.',
      ),
      UpdateLogItem(
        titleEn: 'True Offline Typography, Sync Safety & UI Bug Fixes',
        titleAr: 'خطوط مدمجة تعمل دون إنترنت وإصلاحات المزامنة والواجهة',
        descEn: 'Bundled 48 font files natively for zero network dependency, fixed update notice version/stacking bugs, prevented XP anchor inflation and non-share task deletion, isolated multi-account IDs/caches, and repaired RTL icons and light-mode contrast.',
        descAr: 'دمج الخطوط محلياً بالكامل للعمل دون اتصال، إصلاح عرض الإصدار وتكرار نافذة التحديث، حماية نقاط الخبرة والمهام من التضخم أو الحذف الخاطئ، وتحسين اللغة العربية والتباين.',
      ),
    ],
  ),
  UpdateCategory(
    icon: Icons.verified_user_rounded,
    color: Color(0xFF06B6D4),
    titleEn: 'Offline Auth, Fast Sign-Out & Session Reliability (v1.3.3)',
    titleAr: 'استقرار تسجيل الدخول دون إنترنت وتسجيل الخروج السريع (v1.3.3)',
    items: [
      UpdateLogItem(
        titleEn: 'Offline-Safe Sessions (No False Expiration Alerts)',
        titleAr: 'جلسات آمنة دون إنترنت بدون تنبيهات انتهاء خاطئة',
        descEn: 'Opening the app offline no longer flags your session as expired or wipes local state; cloud sync resumes seamlessly once back online.',
        descAr: 'لم يعد فتح التطبيق بدون إنترنت يظهر تنبيه انتهاء الجلسة بشكل خاطئ، وتستأنف المزامنة تلقائياً فور عودة الاتصال.',
      ),
      UpdateLogItem(
        titleEn: 'Dismissible Session Alert & Working Log Out',
        titleAr: 'إمكانية إغلاق التنبيه وإصلاح زر تسجيل الخروج',
        descEn: 'Added a dismiss button and a working Log Out button to the session banner, and fixed the router loop that blocked opening the login screen.',
        descAr: 'إضافة زر إغلاق وزر تسجيل خروج فعال للتنبيه وإصلاح مشكلة التوجيه التي كانت تمنع فتح شاشة تسجيل الدخول.',
      ),
      UpdateLogItem(
        titleEn: 'Fast Logout, Saved Credentials & Reliable Sign-In',
        titleAr: 'تسجيل خروج فوري وحفظ البيانات وتسجيل دخول سريع',
        descEn: 'Added strict timeouts to prevent slow/hung logouts and logins, preserved saved email & password across sign-outs, and eliminated sync race conditions.',
        descAr: 'تسريع تسجيل الخروج والدخول ومنع التجمّد، وحفظ البريد الإلكتروني وكلمة المرور تلقائياً عند العودة لشاشة الدخول.',
      ),
    ],
  ),
  UpdateCategory(
    icon: Icons.event_repeat_rounded,
    color: Color(0xFF8B5CF6),
    titleEn: 'Weekly Repeating Tasks & Smart Collision Fix (v1.3.2)',
    titleAr: 'المهام الأسبوعية المتكررة وإصلاح تعارض المواعيد (v1.3.2)',
    items: [
      UpdateLogItem(
        titleEn: 'Weekly Repeating Tasks (Day, Time & Duration)',
        titleAr: 'المهام الأسبوعية المتكررة في أيام وأوقات محددة',
        descEn: 'Schedule recurring weekly sessions (e.g. every Wednesday at 08:30 for 90 min) with 1-tap 90m/120m presets, multi-week calendar projection, and automatic next-week creation on completion.',
        descAr: 'جدولة المهام والجلسات الأسبوعية المتكررة (مثل كل أربعاء الساعة 08:30 لمدة 90 دقيقة) مع خيارات سريعة 90د/120د وعرضها على جميع الأسابيع القادمة في التقويم.',
      ),
      UpdateLogItem(
        titleEn: 'Non-Blocking Habits & Prayers During Task Scheduling',
        titleAr: 'عدم تأجيل المهام بسبب العادات أو الصلوات',
        descEn: 'Fixed the task collision system so habits and prayers never push or reschedule tasks away from their chosen time.',
        descAr: 'تحديث نظام التعارض بحيث تبقى المهام في وقتها المحدد تماماً دون إعادة جدولتها عند تداخلها مع عادة أو وقت صلاة.',
      ),
    ],
  ),
  UpdateCategory(
    icon: Icons.wifi_tethering_rounded,
    color: Color(0xFF10B981),
    titleEn: 'Reliability & Widget Fixes (v1.3.1)',
    titleAr: 'إصلاحات الموثوقية والودجات (v1.3.1)',
    items: [
      UpdateLogItem(
        titleEn: 'Wi-Fi OTA Update Downloader & Timeout Recovery',
        titleAr: 'إصلاح تحميل التحديثات عبر الواي فاي',
        descEn: 'Switched Android update checks and APK downloads to native OS active-network HTTP connections with read timeouts so Wi-Fi downloads never hang.',
        descAr: 'اعتماد اتصال الشبكة النشطة لنظام أندرويد في فحص وتحميل التحديثات مع مهلة للانقطاع لمنع التوقف أثناء التحميل عبر الواي فاي.',
      ),
      UpdateLogItem(
        titleEn: 'Prayer Widget Direct Home Launch',
        titleAr: 'إصلاح فتح ودجت مواقيت الصلاة',
        descEn: 'Fixed prayer widget tap URI and added /prayers router guard so tapping always lands smoothly on the main Today screen.',
        descAr: 'إصلاح رابط ودجت مواقيت الصلاة وحماية مسار التوجيه ليفتح التطبيق مباشرة على الشاشة الرئيسية دون أخطاء.',
      ),
    ],
  ),
  UpdateCategory(
    icon: Icons.widgets_rounded,
    color: Color(0xFF00E5FF),
    titleEn: 'Home Screen Widgets & UX (v1.3.0)',
    titleAr: 'ودجات الشاشة الرئيسية وتجربة الاستخدام (v1.3.0)',
    items: [
      UpdateLogItem(
        titleEn: 'Horizontal Arabic Prayer Times Widget (4×1)',
        titleAr: 'ودجت مواقيت الصلاة الأفقي بالعربية (4×1)',
        descEn: 'Sorted left-to-right starting with Fajr, English date alongside Arabic Hijri date, separated Chourok time, active prayer glow, and live next-prayer timer.',
        descAr: 'ترتيب الصلوات من اليسار لليمين بدءاً بالفجر، عرض التاريخ الميلادي بالإنجليزية والتاريخ الهجري بالعربية مع فصل وقت الشروق ومؤقت الصلاة القادمة.',
      ),
      UpdateLogItem(
        titleEn: 'Instant Widget App Launch & Direct Habits Routing',
        titleAr: 'دخول فوري من الودجت وفتح صفحة العادات مباشرة',
        descEn: 'Bypassed splash delay when launching from home screen widgets and enabled direct navigation to Habits.',
        descAr: 'تسريع الدخول من ودجات الشاشة الرئيسية والانتقال الفوري إلى صفحة العادات عند النقر على ودجت العادات.',
      ),
      UpdateLogItem(
        titleEn: 'Spacious Me Screen & Version Cadence',
        titleAr: 'تحسين تصميم شاشة الملف الشخصي وسجل التحديثات',
        descEn: 'Relocated Sign Out to the top bar, moved cloud sync status under Profile, and redesigned Update Log modals with clean version-only badges.',
        descAr: 'نقل زر تسجيل الخروج للشريط العلوي وحالة السحابة أسفل الملف الشخصي، مع إعادة تنسيق بطاقة وقائمة التحديثات بوضوح أكبر.',
      ),
    ],
  ),
  UpdateCategory(
    icon: Icons.mosque_rounded,
    color: Color(0xFF06B6D4),
    titleEn: 'Prayer & Adhan Intelligence',
    titleAr: 'نظام الأذان وتنبيهات الصلاة',
    items: [
      UpdateLogItem(
        titleEn: 'Single-Trigger Fajr Wake-Up',
        titleAr: 'تنبيه الفجر الموحد للاستيقاظ',
        descEn: 'Removed redundant duplicate Fajr alarms. Fajr triggers as one authoritative, unmissable wake-up alarm.',
        descAr: 'إلغاء التنبيهات المكررة لصلاة الفجر، وتوحيدها في تنبيه استيقاظ رئيسي واحد لا يمكن تفويته.',
      ),
      UpdateLogItem(
        titleEn: 'Anti-Sleep Fajr Cognitive Challenge',
        titleAr: 'تحدي الاستيقاظ الذهني لصلاة الفجر',
        descEn: 'Fajr alarm cannot be directly dismissed. Requires solving a mental arithmetic challenge to stop ringing.',
        descAr: 'لا يمكن إغلاق منبه الفجر بضغطة واحدة عابرة، بل يتطلب حل تحدٍ حسابي ذهني لإيقاف الرنين والتأكد من الاستيقاظ.',
      ),
      UpdateLogItem(
        titleEn: 'Isha & Daily Prayers Ringing Dedup',
        titleAr: 'إصلاح التكرار والازدواجية في صلاة العشاء',
        descEn: 'Resolved dual audio playback and overlapping notifications across all prayer times.',
        descAr: 'إصلاح ازدواجية رنين الأذان وإلغاء تكرار الإشعارات المتزامنة في صلاة العشاء وبقية الصلوات.',
      ),
    ],
  ),
  UpdateCategory(
    icon: Icons.calendar_month_rounded,
    color: Color(0xFF3B82F6),
    titleEn: 'Calendar Visual Clarity',
    titleAr: 'وضوح وتمييز ألوان التقويم',
    items: [
      UpdateLogItem(
        titleEn: 'Dedicated Blue Color for Habits',
        titleAr: 'لون أزرق مميز لروتين العادات اليومية',
        descEn: 'Habits are now rendered in distinctive cyber blue to eliminate confusion with green completed tasks.',
        descAr: 'تلوين العادات باللون الأزرق المميز لمنع اللبس والخلط بينها وبين المهام المكتملة ذات اللون الأخضر.',
      ),
      UpdateLogItem(
        titleEn: 'Unique Colors for Each Daily Prayer',
        titleAr: 'ألوان فريدة ومستقلة لكل صلاة',
        descEn: 'Fajr (Dawn Cyan), Dhuhr (Solar Gold), Asr (Sunset Orange), Maghrib (Dusk Crimson), and Isha (Night Violet).',
        descAr: 'الفجر (سماوي الفجر)، الظهر (ذهبي شمسي)، العصر (برتقالي الغروب)، المغرب (قرمزي الشفق)، والعشاء (بنفسجي الليل).',
      ),
    ],
  ),
  UpdateCategory(
    icon: Icons.auto_stories_rounded,
    color: Color(0xFF10B981),
    titleEn: 'Daily Journal & Desktop Refinements',
    titleAr: 'تصميم اليوميات وتحسينات سطح المكتب',
    items: [
      UpdateLogItem(
        titleEn: 'Clutter-Free Mindful Journal & Compact Desktop Card',
        titleAr: 'بطاقة يوميات هادئة وتحسينات بطاقة التحديثات',
        descEn: 'Streamlined daily reflection card, aligned desktop release placement, and reliable GitHub redirect OTA downloads.',
        descAr: 'تبسيط بطاقة اليوميات لتكون مريحة للعين، وتحسين ترتيب بطاقات سطح المكتب وتدفق التحديثات التلقائية.',
      ),
    ],
  ),
];
