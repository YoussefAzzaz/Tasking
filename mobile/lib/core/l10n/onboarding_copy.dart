import 'package:axis/core/l10n/app_localizations.dart';
import 'package:axis/core/l10n/onboarding_copy_ar.dart';
import 'package:axis/core/l10n/onboarding_copy_en.dart';

/// One feature explanation inside an onboarding page.
class OnboardingPoint {
  const OnboardingPoint(this.title, this.body);
  final String title;
  final String body;
}

/// All localized text for one [OnboardingStep], in enum order.
class OnboardingCopy {
  const OnboardingCopy({
    required this.eyebrow,
    required this.title,
    required this.summary,
    required this.points,
  });

  final String eyebrow;
  final String title;
  final String summary;
  final List<OnboardingPoint> points;
}

/// Onboarding strings kept out of the (already oversized) core localization
/// file. Still resolved through [AppLocalizations] so `en` / `ar` stay in parity.
extension OnboardingL10n on AppLocalizations {
  List<OnboardingCopy> get onboardingPages =>
      isArabic ? onboardingCopyAr : onboardingCopyEn;

  // Chrome
  String get onboardingSkip => isArabic ? 'تخطي' : 'Skip';
  String get onboardingNext => isArabic ? 'التالي' : 'Next';
  String get onboardingBack => isArabic ? 'السابق' : 'Back';
  String get onboardingStart => isArabic ? 'ابدأ استخدام AXIS' : 'Start using AXIS';
  String get onboardingClose => isArabic ? 'إغلاق' : 'Close';
  String onboardingStepCounter(int current, int total) => isArabic
      ? 'الخطوة $current من $total'
      : 'Step $current of $total';
  String get onboardingSkippedHint => isArabic
      ? 'يمكنك إعادة الجولة في أي وقت من حسابي أو الإعدادات ← جولة التطبيق.'
      : 'Replay the tour any time from Me / Profile & Settings → App Tour.';

  // Welcome step
  String get onboardingLanguageLabel =>
      isArabic ? 'لغة التطبيق' : 'App language';

  // Tasks step
  String get onboardingQuickAddLabel =>
      isArabic ? 'مثال على الإضافة السريعة' : 'Quick-add example';

  // Widgets step
  String get onboardingWidgetTasks => isArabic ? 'مهام اليوم' : 'Today Tasks';
  String get onboardingWidgetPrayer =>
      isArabic ? 'مواقيت الصلاة' : 'Prayer Times';
  String get onboardingWidgetHabits =>
      isArabic ? 'سلاسل العادات' : 'Habit Streaks';
  String get onboardingWidgetHowTo =>
      isArabic ? 'الإضافة: ' : 'How to add: ';
  String get onboardingWidgetHint => isArabic
      ? 'اضغط مطولًا على الشاشة الرئيسية ← الودجات ← AXIS. المس الودجة لفتح شاشتها.'
      : 'Long-press your home screen → Widgets → AXIS. Tap any widget to jump in.';
  String get onboardingWidgetsAndroidOnly => isArabic
      ? 'ودجات الشاشة الرئيسية متاحة في تطبيق أندرويد.'
      : 'Home screen widgets are available in the Android app.';

  // Setup step
  String get onboardingAdhanCardTitle =>
      isArabic ? 'جاهزية تنبيهات الأذان' : 'Adhan alarm readiness';
  String get onboardingAdhanCardBody => isArabic
      ? 'افحص أذونات التنبيه الدقيق وملء الشاشة والبطارية حتى يصلك الأذان في موعده.'
      : 'Check the exact alarm, full-screen and battery permissions so the Adhan arrives on time.';
  String get onboardingAdhanCardAction =>
      isArabic ? 'فحص الأذونات' : 'Check permissions';

  // Settings entry point
  String get appTourTitle => isArabic ? 'جولة التطبيق' : 'App Tour';
  String get appTourSubtitle => isArabic
      ? 'أعد مشاهدة شرح الميزات وودجات الشاشة الرئيسية'
      : 'Replay the feature guide, including home screen widgets';
  String get appTourAction => isArabic ? 'ابدأ الجولة' : 'Start tour';
}
