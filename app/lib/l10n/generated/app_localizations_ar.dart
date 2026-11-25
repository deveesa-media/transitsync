// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'TransitSync';

  @override
  String get loading => 'جارٍ التحميل…';

  @override
  String get errorTitle => 'حدث خطأ ما';

  @override
  String get errorBody => 'تأكد من اتصالك بالإنترنت ثم حاول مرة أخرى.';

  @override
  String get retry => 'حاول مرة أخرى';

  @override
  String get homeGreeting => 'إلى أين تريد الذهاب اليوم؟';

  @override
  String get whereTo => 'خطط لرحلتك';

  @override
  String get settings => 'الإعدادات';

  @override
  String get fromLabel => 'من';

  @override
  String get toLabel => 'إلى';

  @override
  String get leaveAt => 'متى تريد المغادرة؟';

  @override
  String get leaveNow => 'الآن';

  @override
  String get chooseTime => 'اختر وقتًا';

  @override
  String get chooseStation => 'اختر مكانًا';

  @override
  String get chooseBothPlaces => 'من فضلك اختر نقطة البداية ووجهتك.';

  @override
  String get searchTrips => 'ابحث عن رحلات';

  @override
  String get swapPlaces => 'عكس الاتجاه';

  @override
  String get resultsTitle => 'رحلاتك';

  @override
  String get fastestTag => 'الأسرع';

  @override
  String get noTrips => 'لم نجد رحلات. جرّب وقتًا آخر.';

  @override
  String get minUnit => 'دقيقة';

  @override
  String durationShort(int minutes) {
    return '$minutes د';
  }

  @override
  String waitMinutes(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'ستنتظر $minutes دقيقة',
      few: 'ستنتظر $minutes دقائق',
      two: 'ستنتظر دقيقتين',
      one: 'ستنتظر دقيقة واحدة',
    );
    return '$_temp0';
  }

  @override
  String transfersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count تغيير',
      few: '$count تغييرات',
      two: 'تغييران',
      one: 'تغيير واحد',
      zero: 'بدون تغيير',
    );
    return '$_temp0';
  }

  @override
  String departsAt(String time) {
    return 'تنطلق الساعة $time';
  }

  @override
  String arriveAt(String time) {
    return 'تصل الساعة $time';
  }

  @override
  String get statusLive => 'مباشر';

  @override
  String get statusScheduled => 'حسب الجدول';

  @override
  String get sourceLive => 'مباشر';

  @override
  String get sourcePredicted => 'تقديري';

  @override
  String get crowdLow => 'أماكن كثيرة';

  @override
  String get crowdMedium => 'بعض الوقوف';

  @override
  String get crowdHigh => 'مزدحم جدًا';

  @override
  String get tripTitle => 'رحلتك';

  @override
  String stepNumber(int n) {
    return 'الخطوة $n';
  }

  @override
  String get modeMetro => 'المترو';

  @override
  String get modeBus => 'الأتوبيس';

  @override
  String get modeMicrobus => 'الميكروباص';

  @override
  String get modeWalk => 'المشي';

  @override
  String legInstruction(
    String mode,
    String line,
    String origin,
    String destination,
  ) {
    return 'اركب $mode $line من $origin إلى $destination';
  }

  @override
  String walkInstruction(String destination) {
    return 'امشِ إلى $destination';
  }

  @override
  String get rateTitle => 'كيف كانت الرحلة؟';

  @override
  String get rateThanks => 'شكرًا لك! هذا يساعد الركاب الآخرين.';

  @override
  String get appearance => 'المظهر';

  @override
  String get themeSystem => 'تلقائي';

  @override
  String get themeLight => 'نهاري';

  @override
  String get themeDark => 'ليلي';

  @override
  String get language => 'اللغة';

  @override
  String get languageSystem => 'لغة الجهاز';

  @override
  String get largeText => 'نص كبير';

  @override
  String get largeTextHint => 'يكبّر النص في كل الشاشات';

  @override
  String get adminTitle => 'لوحة تحكم TransitSync';

  @override
  String get signIn => 'تسجيل الدخول';

  @override
  String get signOut => 'تسجيل الخروج';

  @override
  String get email => 'البريد الإلكتروني';

  @override
  String get password => 'كلمة المرور';

  @override
  String get fieldRequired => 'هذا الحقل مطلوب';

  @override
  String get demoLoginNote =>
      'وضع تجريبي: أي بريد وكلمة مرور سيعملان. تسجيل الدخول الحقيقي يتم من الخادم.';

  @override
  String get navOverview => 'نظرة عامة';

  @override
  String get navDemand => 'الطلب';

  @override
  String get navLines => 'الخطوط';

  @override
  String get navFleet => 'المركبات';

  @override
  String get navPerformance => 'النتائج';

  @override
  String get kpiPassengers => 'ركاب اليوم';

  @override
  String get kpiAvgWait => 'متوسط الانتظار';

  @override
  String get kpiBusyLines => 'خطوط مزدحمة';

  @override
  String get kpiFleetUse => 'استغلال المركبات';

  @override
  String get busiestLines => 'أكثر الخطوط ازدحامًا الآن';

  @override
  String get demandTitle => 'الركاب المتوقعون حسب الساعة';

  @override
  String get legendPredicted => 'التوقع';

  @override
  String get legendActual => 'حتى الآن اليوم';

  @override
  String peakHourLabel(String time) {
    return 'ساعة الذروة: $time';
  }

  @override
  String loadPercent(int percent) {
    return 'ممتلئ بنسبة $percent%';
  }

  @override
  String vehiclesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مركبة',
      few: '$count مركبات',
      two: 'مركبتان',
      one: 'مركبة واحدة',
    );
    return '$_temp0';
  }

  @override
  String get healthNormal => 'تعمل بشكل طبيعي';

  @override
  String get healthDelayed => 'تأخيرات';

  @override
  String get fleetTitle => 'المركبات على كل خط';

  @override
  String get fleetNow => 'الآن';

  @override
  String get fleetSuggested => 'اقتراح TransitSync';

  @override
  String fleetSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مركبة',
      few: '$count مركبات',
      two: 'مركبتين',
      one: 'مركبة واحدة',
    );
    return 'يقترح TransitSync نقل $_temp0 بين الخطوط.';
  }

  @override
  String get perfTitle => 'TransitSync مقابل الطريقة التقليدية';

  @override
  String get perfTraditional => 'التقليدي';

  @override
  String get perfTransitSync => 'TransitSync';

  @override
  String get metricAvgWait => 'متوسط الانتظار (دقيقة)';

  @override
  String get metricUtilization => 'استغلال المركبات (%)';

  @override
  String get metricCrowded => 'ساعات الازدحام على الخطوط';

  @override
  String improvedBy(int percent) {
    return 'أفضل بنسبة $percent%';
  }

  @override
  String get simulatedNote => 'النتائج من شبكة محاكاة وليست بيانات حية.';

  @override
  String get modeTrain => 'القطار';

  @override
  String get reduceMotion => 'تقليل الحركة';

  @override
  String get reduceMotionHint => 'يوقف الحركات والأنيميشن';

  @override
  String get demoDataNote => 'بيانات تجريبية: المواعيد والزحام محاكاة.';

  @override
  String get chooseGovernorate => 'اختر المحافظة';

  @override
  String get searchHint => 'ابحث';

  @override
  String placesIn(String governorate) {
    return 'الأماكن في $governorate';
  }

  @override
  String get noDataForGovernorate =>
      'لا توجد بيانات مواصلات لهذه المحافظة بعد.';

  @override
  String get exploreMap => 'استكشف الخريطة';

  @override
  String get mapTitle => 'خريطة المواصلات';

  @override
  String get mapRegion => 'المدينة والدولة';

  @override
  String get mapModes => 'أنواع النقل';

  @override
  String mapStationCount(int count) {
    return '$count محطة';
  }

  @override
  String mapLineCount(int count) {
    return '$count خط مرسوم';
  }

  @override
  String get mapNoStations => 'لا توجد محطات لهذا النوع في هذه المنطقة.';

  @override
  String get mapOsmAttribution => 'خرائط مجتمعية من OpenStreetMap وليست رسمية';

  @override
  String get mapSourceOfficial => 'مصدر رسمي';

  @override
  String get mapSourceOpenData => 'بيانات مفتوحة';

  @override
  String get mapSourceOsm => 'OpenStreetMap · مجتمعي';

  @override
  String get noSchedulesAvailable =>
      'لا تتوفر جداول مواعيد موثوقة بعد؛ لذلك لا يمكن عرض نتائج رحلات.';

  @override
  String get modeTram => 'الترام';

  @override
  String get modeFerry => 'العبّارة';
}
