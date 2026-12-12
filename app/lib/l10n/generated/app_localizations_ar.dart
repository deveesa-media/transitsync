// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get mapStationPromptTitle => 'محطتك القريبة';

  @override
  String get mapStationPromptSubtitle => 'اضغط لاختيار محطة';

  @override
  String get crowdRatingLegend => 'تقييمات المحطات';

  @override
  String get crowdGood => 'تقييم جيد';

  @override
  String get crowdModerate => 'تقييم متوسط';

  @override
  String get crowdBad => 'تقييم سيئ';

  @override
  String crowdStationAlert(String station) {
    return 'تنبيه: تقييم هذه المحطة سيئ: $station';
  }

  @override
  String crowdBetterStation(String station, String distance) {
    return 'محطة أفضل قريبة: $station ($distance م)';
  }

  @override
  String get crowdNoBetterStation => 'دي افضل محطة متاحة';

  @override
  String get transportCompareTitle => 'مقارنة وسائل النقل';

  @override
  String get transportTrain => 'قطار';

  @override
  String get transportMetro => 'مترو';

  @override
  String transportCompareFare(String amount, String currency) {
    return 'السعر الموثق: $amount $currency';
  }

  @override
  String get transportCompareNoFare => 'لا توجد قيمة سعر موثقة لهذا المسار';

  @override
  String transportCompareDeparture(String time) {
    return 'موعد المغادرة: $time';
  }

  @override
  String get transportCompareNoSchedule => 'لا توجد مواعيد موثقة لهذا الخط';

  @override
  String transportCompareRecommendation(String mode, String reason) {
    return 'ترشيح الذكاء الاصطناعي: $mode — $reason';
  }

  @override
  String get transportCompareReason => 'أقل سعر موثق مع موعد مؤكد';

  @override
  String get stationMetroName => 'محطة مترو';

  @override
  String get optionTileMissingTitle => 'عنصر بدون اسم';

  @override
  String get homeFromPrompt => 'من فين؟';

  @override
  String get homeToPrompt => 'لفين؟';

  @override
  String get homeLinesTitle => 'خطوطك';

  @override
  String get homeNearestTitle => 'أقرب محطة ليك';

  @override
  String homeLineStationCount(String count) {
    return '$count محطة';
  }

  @override
  String get meetingPointPrompt => 'اختر نقطة التقابل';

  @override
  String get homeOperationalPressureTitle => 'مؤشر الضغط التشغيلي';

  @override
  String get homePressureLoadFailed =>
      'تعذر جلب بيانات المؤشر في الوقت الحالي.';

  @override
  String get homePressureLoading => 'جارٍ جلب بيانات الضغط...';

  @override
  String get homePressureLow => 'ضغط منخفض';

  @override
  String get homePressureMedium => 'ضغط متوسط';

  @override
  String get homePressureHigh => 'ضغط مرتفع';

  @override
  String get homePressureUnknown => 'غير معروف';

  @override
  String homeScheduledTripsPerHour(String count) {
    return 'رحلات مجدولة في الساعة: $count';
  }

  @override
  String get homePressureDisclaimer =>
      'مؤشر تقديري مستند إلى الجدول، وليس قياسًا مباشرًا لازدحام الركاب.';

  @override
  String get homeNoLinesAvailable => 'لا توجد خطوط متاحة حالياً';

  @override
  String get settingsMyPlaces => 'أماكني';

  @override
  String settingsPlacesCount(int count) {
    return '$count أماكن';
  }

  @override
  String get mapRegionEgypt => 'مصر';

  @override
  String get mapFilterMetro => 'المترو';

  @override
  String get mapFilterTrain => 'القطار';

  @override
  String get mapFilterMonorail => 'مونوريل';

  @override
  String get mapFilterElectricTrain => 'قطار كهربائي';

  @override
  String get mapFilterBrt => 'الترددي';

  @override
  String get greaterCairo => 'القاهرة الكبرى';

  @override
  String mapPartialStationsNotice(int count) {
    return 'المحطات المدرجة حاليًا: $count.';
  }

  @override
  String mapNoStationsForType(String mode, String city) {
    return 'لا توجد محطات $mode في $city.';
  }

  @override
  String get mapLegend => 'دليل الألوان';

  @override
  String get mapZoomIn => 'تكبير الخريطة';

  @override
  String get mapZoomOut => 'تصغير الخريطة';

  @override
  String get mapFullscreen => 'ملء الشاشة';

  @override
  String get mapExitFullscreen => 'إنهاء ملء الشاشة';

  @override
  String get appName => 'ترانزيت سينك';

  @override
  String get loading => 'جارٍ التحميل…';

  @override
  String get errorTitle => 'حدث خطأ ما';

  @override
  String get errorBody => 'تعذر تحميل البيانات. حاول مرة أخرى.';

  @override
  String get tripsServerUnavailable =>
      'خدمة الرحلات لا تستجيب الآن. حاول مرة أخرى.';

  @override
  String get tripsApiError => 'أعاد خادم الرحلات خطأ. حاول مرة أخرى.';

  @override
  String get retry => 'حاول مرة أخرى';

  @override
  String get retryStations => 'حاول تاني';

  @override
  String stationsLoadedCount(int count) {
    return 'وصلت $count محطة';
  }

  @override
  String get homeGreeting => 'إلى أين تريد الذهاب اليوم؟';

  @override
  String get navigationHome => 'الرئيسية';

  @override
  String get navigationMap => 'الخريطة';

  @override
  String get navigationPlanTrip => 'خطط لرحلتك';

  @override
  String get navigationProfile => 'الملف';

  @override
  String get moreTitle => 'المزيد';

  @override
  String get mapTilesOfflineCache =>
      'وضع بدون نت - الخريطة المحفوظة والمحطات شغالة.';

  @override
  String get mapAutoCacheDescription =>
      'الخريطة بتتحفظ تلقائي وانت بتتصفح، وهتشتغل من غير نت في الأماكن اللي فتحتها قبل كده';

  @override
  String get mapAutoCacheEnabled => 'تم تفعيل الحفظ التلقائي';

  @override
  String get mapAutoCacheUnavailable =>
      'ميزة الحفظ التلقائي للخريطة لا تعمل على هذا النظام.';

  @override
  String get mapClearSaved => 'مسح الخريطة المحفوظة';

  @override
  String get mapCacheCleared => 'تم مسح الخريطة المحفوظة.';

  @override
  String get mapCacheClearFailed => 'تعذر مسح الخريطة المحفوظة.';

  @override
  String get mapDownloadArea => 'حمّل خريطة المنطقة';

  @override
  String get mapDownloadMinya => 'تحميل خريطة المنيا للاستخدام بدون نت';

  @override
  String get mapOfflineMapStatusTitle => 'حالة الخريطة بدون نت';

  @override
  String mapOfflineMapStatus(int tiles, String megabytes) {
    return 'حالة الخريطة بدون نت: $tiles مربعات محفوظة، $megabytes م.ب';
  }

  @override
  String mapDownloadEstimate(int tiles, String megabytes) {
    return 'تقديري: $tiles مربعاً، نحو $megabytes ميغابايت (20 كيلوبايت لكل مربع).';
  }

  @override
  String mapDownloadProgress(int percent, int tiles) {
    return 'تمت محاولة $tiles مربعاً · $percent٪';
  }

  @override
  String get mapDownloadCancel => 'إلغاء';

  @override
  String get mapDownloadProviderUnavailable =>
      'اختر مزود خرائط يسمح بالتخزين والتنزيل؛ لا يجوز تنزيل مربعات خرائط الشوارع المفتوحة العامة بالجملة.';

  @override
  String get mapDownloadFailed =>
      'تعذر تنزيل الخريطة. تحقق من الاتصال وحاول مرة أخرى.';

  @override
  String get mapDownloadCompleted =>
      'أصبحت خريطة المنطقة متاحة للاستخدام دون اتصال.';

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
  String get clearSelection => 'مسح الاختيار';

  @override
  String get searchNoTripsFromStation => 'لا توجد رحلات متاحة من هذه المحطة';

  @override
  String get searchNoOriginsToStation => 'لا توجد رحلات متاحة إلى هذه المحطة';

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
  String get paretoCheapest => 'الأرخص';

  @override
  String get paretoGreenest => 'الأقل انبعاثًا';

  @override
  String get paretoFastAndCheap => 'سريع ورخيص';

  @override
  String aiChatPreferenceLabel(String preference) {
    return 'التفضيل: $preference';
  }

  @override
  String resultsRouteSemantics(String category, String duration) {
    return 'نتيجة المسار، $category، $duration';
  }

  @override
  String resultsRouteDuration(String minutes) {
    return '$minutes دقيقة';
  }

  @override
  String resultsPredictedEta(String minutes) {
    return 'متوقع: $minutes دقيقة بناءً على سجل رحلاتك';
  }

  @override
  String get paretoFewestTransfers => 'أقل تبديلات';

  @override
  String get paretoBalanced => 'متوازن';

  @override
  String get noTrips => 'لم نجد رحلات. جرّب وقتًا آخر.';

  @override
  String get journeyNoRoute => 'لا توجد رحلة لهذا المسار.';

  @override
  String journeyTotalPrice(String price) {
    return 'إجمالي السعر: $price جنيه';
  }

  @override
  String get journeyPriceUpdated => 'تم تحديث السعر';

  @override
  String get journeyOfflinePrice => 'السعر النهائي دون اتصال';

  @override
  String journeyTotalDuration(String duration) {
    return 'إجمالي الوقت: $duration';
  }

  @override
  String journeyCarbonEstimate(String amount) {
    return 'توفير تقديري لثاني أكسيد الكربون مقارنة بالسيارة (خط مستقيم): $amount كجم';
  }

  @override
  String journeyTotalCarbonEstimate(String amount) {
    return 'إجمالي التوفير التقديري لثاني أكسيد الكربون مقارنة بالسيارة (خط مستقيم): $amount كجم';
  }

  @override
  String get journeyCarbonUnavailable =>
      'تقدير ثاني أكسيد الكربون غير متاح لهذا المسار.';

  @override
  String get journeyFareGuidanceOnly =>
      'إرشاد سعري فقط؛ الجداول ومدد الرحلات غير موثقة.';

  @override
  String get journeyFareCheckBooking =>
      'تحقق من موقع حجز السكك الحديدية المصرية.';

  @override
  String journeyFareFirstClass(String price) {
    return 'الدرجة الأولى: $price';
  }

  @override
  String journeyFareSecondClass(String price) {
    return 'الدرجة الثانية: $price';
  }

  @override
  String journeyFareFirstTotal(String price) {
    return 'إجمالي الدرجة الأولى: $price جنيه';
  }

  @override
  String journeyFareSecondTotal(String price) {
    return 'إجمالي الدرجة الثانية: $price جنيه';
  }

  @override
  String get journeyFareFirstTotalUnknown =>
      'إجمالي الدرجة الأولى غير متاح؛ تحقق من موقع السكك الحديدية المصرية.';

  @override
  String get journeyFareSecondTotalUnknown =>
      'إجمالي الدرجة الثانية غير متاح؛ تحقق من موقع السكك الحديدية المصرية.';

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
  String get expectedCrowdingLabel => 'الازدحام المتوقع (حسب الوقت)';

  @override
  String get expectedCrowdingLight => 'خفيف';

  @override
  String get expectedCrowdingModerate => 'متوسط';

  @override
  String get expectedCrowdingBusy => 'مزدحم';

  @override
  String get tripTitle => 'رحلتك';

  @override
  String stepNumber(int n) {
    return 'الخطوة $n';
  }

  @override
  String get modeMetro => 'المترو';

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
  String get themeLight => 'وضع نهاري';

  @override
  String get themeDark => 'وضع ليلي';

  @override
  String get language => 'اللغة';

  @override
  String get languageSystem => 'لغة الجهاز';

  @override
  String get languageOptionArabic => 'العربية';

  @override
  String get languageOptionEnglish => 'الإنجليزية';

  @override
  String get languageOptionFrench => 'الفرنسية';

  @override
  String get languageOptionGerman => 'الألمانية';

  @override
  String get languageOptionItalian => 'الإيطالية';

  @override
  String get largeText => 'نص كبير';

  @override
  String get largeTextHint => 'يكبّر النص في كل الشاشات';

  @override
  String get adminTitle => 'لوحة تحكم ترانزيت سينك';

  @override
  String get adminNavTrips => 'الرحلات';

  @override
  String get adminNavReports => 'البلاغات';

  @override
  String get adminSidebarMissingCoordinates => 'الإحداثيات الناقصة';

  @override
  String get adminSidebarTrains => 'القطارات';

  @override
  String get adminTrainRoutesTitle => 'قطارات - مواعيد وأسعار';

  @override
  String get adminExpandSidebar => 'توسيع الشريط الجانبي';

  @override
  String get adminCollapseSidebar => 'طي الشريط الجانبي';

  @override
  String get adminWorkspaceLabel => 'مساحة العمل';

  @override
  String get adminDashboardSearchHint => 'ابحث في لوحة التحكم...';

  @override
  String get adminLastTrips => 'آخر الرحلات';

  @override
  String get adminLastSevenDays => 'الرحلات خلال آخر ٧ أيام';

  @override
  String get adminNoTripActivity => 'لا توجد رحلات مسجلة خلال آخر ٧ أيام.';

  @override
  String get adminDashboardTrendUnavailable => 'غير متاح';

  @override
  String get adminDashboardFirestoreTotal => 'الإجمالي من قاعدة البيانات';

  @override
  String get adminDashboardTripCountSource => 'إجمالي مجموعة الرحلات';

  @override
  String get adminDashboardReportCountSource =>
      'عدد سجلات البلاغات من واجهة البرمجة';

  @override
  String get adminDashboardUserCountUnavailable =>
      'مصدر عدد المستخدمين غير متصل';

  @override
  String get adminViewAll => 'عرض الكل';

  @override
  String get adminRecordId => 'رقم السجل';

  @override
  String get adminStationCoordinates => 'الإحداثيات';

  @override
  String get adminStatus => 'الحالة';

  @override
  String get adminActions => 'الإجراءات';

  @override
  String get adminStatusActive => 'نشطة';

  @override
  String get adminStatusInactive => 'غير نشطة';

  @override
  String get adminAllOption => 'الكل';

  @override
  String get adminStationSearchHint => 'ابحث باسم المحطة';

  @override
  String adminPageOfPages(Object page, Object pages) {
    return 'صفحة $page من $pages';
  }

  @override
  String get adminPreviousPage => 'الصفحة السابقة';

  @override
  String get adminNextPage => 'الصفحة التالية';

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
  String get fleetSuggested => 'اقتراح ترانزيت سينك';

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
    return 'يقترح ترانزيت سينك نقل $_temp0 بين الخطوط.';
  }

  @override
  String get perfTitle => 'ترانزيت سينك مقابل الطريقة التقليدية';

  @override
  String get perfTraditional => 'التقليدي';

  @override
  String get perfTransitSync => 'ترانزيت سينك';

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
  String get modeTrain => 'القطار';

  @override
  String get chooseGovernorate => 'اختر المحافظة';

  @override
  String get searchHint => 'ابحث';

  @override
  String get stationSearchHint => 'ابحث عن محطة';

  @override
  String get chooseCityHint => 'اختر مدينة';

  @override
  String placesIn(String governorate) {
    return 'الأماكن في $governorate';
  }

  @override
  String get noDataForGovernorate =>
      'لم تُعتمد بيانات مواصلات موثوقة لهذه المحافظة بعد.';

  @override
  String get noData => 'لا توجد بيانات';

  @override
  String get exploreMap => 'استكشف الخريطة';

  @override
  String get mapTitle => 'خريطة المواصلات';

  @override
  String get priceNotAvailable => 'السعر غير متوفر';

  @override
  String trainNumberLabel(String number) {
    return 'قطار $number';
  }

  @override
  String get mapRegion => 'المدينة';

  @override
  String get mapModes => 'أنواع النقل';

  @override
  String mapStationCount(int count) {
    return '$count محطة';
  }

  @override
  String get mapLimitedCoverage => 'بيانات محدودة';

  @override
  String mapLineCount(int count) {
    return '$count خط مرسوم';
  }

  @override
  String get mapNoStations => 'لا توجد محطات لهذا النوع في هذه المنطقة.';

  @override
  String get stationEnglishOnly => 'الاسم بالإنجليزية فقط';

  @override
  String get stationWithoutName => 'محطة بدون اسم';

  @override
  String get mapNoLineRoutes => 'لا توجد مسارات خطوط لهذه المدينة.';

  @override
  String get mapTilesError =>
      'تعذّر تحميل خلفية الخريطة؛ المحطات والخطوط ما زالت ظاهرة.';

  @override
  String get mapMeetingPointFirstPrompt => 'اختار النقطة الأولى على الخريطة.';

  @override
  String get mapMeetingPointSecondPrompt => 'اختار النقطة الثانية على الخريطة.';

  @override
  String get mapMeetingPointError => 'تعذّر تحديد محطة تقابل.';

  @override
  String mapMeetingPointDistanceFirst(String distance) {
    return 'المسافة من النقطة الأولى: $distance';
  }

  @override
  String mapMeetingPointDistanceSecond(String distance) {
    return 'المسافة من النقطة الثانية: $distance';
  }

  @override
  String mapDistanceKilometers(String distance) {
    return '$distance كم';
  }

  @override
  String mapDistanceMeters(int distance) {
    return '$distance م';
  }

  @override
  String mapCompareDistance(String distance) {
    return 'المسافة: $distance';
  }

  @override
  String mapCompareWalkingTime(int minutes) {
    return 'زمن المشي المتوقع: $minutes دقيقة';
  }

  @override
  String mapComparePrice(String price) {
    return 'السعر: $price';
  }

  @override
  String get mapStartTrip => 'ابدأ الرحلة';

  @override
  String get mapMeetingPointButton => 'قارن بين نقطتين';

  @override
  String get mapOfflineNotice => 'وضع بدون إنترنت - المحطات متاحة.';

  @override
  String get mapOfflineRoadNotice =>
      'وضع بدون إنترنت - المحطات متاحة، وقد لا تتوفر خريطة الشوارع.';

  @override
  String get mapReload => 'إعادة تحميل الخريطة';

  @override
  String get mapUnavailable => 'تعذّر تشغيل الخريطة على هذا الجهاز.';

  @override
  String get mapLoadFailure => 'تعذّر تحميل الخريطة.';

  @override
  String get mapCancelLoading => 'إلغاء التحميل';

  @override
  String get mapLoadCancelled => 'تم إلغاء تحميل الخريطة.';

  @override
  String get mapPickerSearchHint => 'ابحث عن مكان أو محطة...';

  @override
  String get mapPickerSearchFailure => 'تعذّر البحث عن العنوان.';

  @override
  String get mapPickerResolvingAddress => 'جاري تحديد العنوان...';

  @override
  String get mapPickerConfirm => 'تأكيد المكان';

  @override
  String get editPlace => 'تعديل المكان';

  @override
  String get placeNameExample => 'مثال: الجيم، بيت جدتي، الدرس';

  @override
  String get placeOnMap => 'المكان على الخريطة';

  @override
  String get placeChooseOnMap => 'اضغط لاختيار المكان';

  @override
  String get placeNameRequired => 'اكتب اسم المكان.';

  @override
  String placeNameLength(int min, int max) {
    return 'يجب أن يتراوح اسم المكان بين $min و$max حرفًا.';
  }

  @override
  String get placeSelectOnMap => 'اختر المكان من الخريطة أولًا.';

  @override
  String get placeOutsideEgypt => 'اختر مكانًا داخل مصر.';

  @override
  String get placeNotFound => 'المكان غير موجود.';

  @override
  String placeSaved(String name) {
    return 'تم حفظ $name.';
  }

  @override
  String get placeDeleteTitle => 'حذف المكان؟';

  @override
  String placeDeleteConfirmation(String name) {
    return 'متأكد من حذف $name؟';
  }

  @override
  String get placesFixedTitle => 'أماكن ثابتة';

  @override
  String get emptyCustomPlacesTitle => 'لسه مفيش أماكن مخصصة';

  @override
  String get emptyCustomPlacesHint => 'ضيف الجيم، الدرس، بيت جدتك...';

  @override
  String savedPlacesLimit(int count) {
    return 'وصلت للحد الأقصى، وهو $count أماكن.';
  }

  @override
  String get nearbyLocationRequired => 'فعّل الموقع عشان نجيب أقرب محطة ليك.';

  @override
  String get nearbyDistanceUnavailable => 'فعّل الموقع لعرض المسافة.';

  @override
  String preferencesLoadError(String error) {
    return 'تعذّر تحميل الإعدادات: $error';
  }

  @override
  String get mapOsmAttribution => '© مساهمو خرائط الشوارع المفتوحة';

  @override
  String get mapSourceOfficial => 'مصدر رسمي';

  @override
  String get mapSourceOpenData => 'بيانات مفتوحة';

  @override
  String get mapSourceOsm => 'خرائط الشوارع المفتوحة · مجتمعي';

  @override
  String get mapSourceGoogleMaps => 'خرائط جوجل';

  @override
  String get noSchedulesAvailable =>
      'لا تتوفر جداول مواعيد موثوقة بعد؛ لذلك لا يمكن عرض نتائج رحلات.';

  @override
  String get onboardingTitle => 'إعداد ترانزيت سينك';

  @override
  String get onboardingIntro =>
      'اختر ما يجعل رحلاتك أسهل. يمكنك تغيير اختياراتك لاحقًا من الإعدادات.';

  @override
  String get onboardingLanguageTitle => 'اختر لغتك';

  @override
  String get onboardingTextSizeTitle => 'اختر حجم النص';

  @override
  String get textSizeHint => 'شاهد معاينة النص أثناء تغيير حجمه.';

  @override
  String get textPreview => 'إعداد مناسب يجعل رحلتك أوضح.';

  @override
  String get textSizeSmall => 'صغير';

  @override
  String get textSizeNormal => 'عادي';

  @override
  String get textSizeLarge => 'كبير';

  @override
  String get textSizeVeryLarge => 'كبير جدًا';

  @override
  String get onboardingThemeTitle => 'اختر المظهر';

  @override
  String get themePreviewHint => 'عاين شكل التطبيق أو اتبع مظهر جهازك.';

  @override
  String get onboardingWalkingTitle => 'كيف تفضّل المشي؟';

  @override
  String get walkingTimeHint =>
      'تساعد هذه الاختيارات على تقدير وقت المشي إلى المحطة؛ المسافة تقريبية.';

  @override
  String get walkingSpeedTitle => 'سرعة المشي';

  @override
  String get paceSlow => 'هادئ';

  @override
  String get paceNormal => 'عادي';

  @override
  String get paceFast => 'سريع';

  @override
  String get maxWalkingDistanceTitle => 'أقصى مسافة مشي للمحطة';

  @override
  String walkDistance(int meters) {
    String _temp0 = intl.Intl.pluralLogic(
      meters,
      locale: localeName,
      other: '$meters م',
    );
    return '$_temp0';
  }

  @override
  String get onboardingPlacesTitle => 'احفظ الأماكن المهمة';

  @override
  String get onboardingPlacesHint =>
      'اختياري: اختر البيت أو الشغل من قائمة المحطات الحالية.';

  @override
  String get homePlace => 'البيت';

  @override
  String get workPlace => 'الشغل';

  @override
  String get onboardingLocationTitle => 'استخدم موقعك';

  @override
  String get locationRationale =>
      'يساعد الموقع في العثور على أقرب محطة ومتابعة المشي. يبقى على هذا الجهاز.';

  @override
  String get requestLocation => 'السماح بالموقع';

  @override
  String get locationGranted => 'إذن الموقع جاهز.';

  @override
  String get locationDenied =>
      'تعذّر تحديد الموقع أو رُفض الإذن. يمكنك اختيار محطة يدويًا.';

  @override
  String get chooseManually => 'سأختار يدويًا';

  @override
  String get onboardingNext => 'التالي';

  @override
  String get onboardingSkip => 'تخطي';

  @override
  String get onboardingFinish => 'إنهاء';

  @override
  String get settingsFontSize => 'حجم النص';

  @override
  String get adminTextScaleSmall => 'صغير';

  @override
  String get adminTextScaleNormal => 'عادي (افتراضي)';

  @override
  String get adminTextScaleLarge => 'كبير';

  @override
  String get adminTextScaleExtraLarge => 'كبير جدا';

  @override
  String get settingsWalking => 'تفضيلات المشي';

  @override
  String get resetOnboarding => 'إعادة التجهيز';

  @override
  String get offlineBannerText =>
      'أنت أوفلاين. نستخدم بيانات المواصلات المحفوظة.';

  @override
  String offlineBannerUpdated(String time) {
    return 'وضع أوفلاين - آخر تحديث: $time';
  }

  @override
  String get offlineBannerNoUpdate => 'وضع أوفلاين - لم يُحفظ تحديث سابق';

  @override
  String get connectionStatusUnavailable => 'تعذّر معرفة حالة الاتصال.';

  @override
  String get savedItemsTitle => 'المحفوظات';

  @override
  String get savedItemUnavailable => 'لا توجد تفاصيل محفوظة لهذا العنصر';

  @override
  String get cancel => 'إلغاء';

  @override
  String get savedPlacesTitle => 'الأماكن المحفوظة';

  @override
  String get savedRoutesTitle => 'الطرق المحفوظة';

  @override
  String get recentTripsTitle => 'الرحلات الأخيرة';

  @override
  String get favoritesTitle => 'المحطات والخطوط المفضلة';

  @override
  String get addPlace => 'إضافة مكان';

  @override
  String get placeName => 'اسم المكان';

  @override
  String get emptySavedPlaces => 'لا توجد أماكن محفوظة بعد.';

  @override
  String get emptySavedRoutes => 'لا توجد طرق محفوظة بعد.';

  @override
  String get emptyRecentTrips => 'ستظهر عمليات البحث الأخيرة هنا.';

  @override
  String get emptyFavorites => 'لا توجد محطات أو خطوط مفضلة بعد';

  @override
  String get saveRoute => 'حفظ الطريق';

  @override
  String get routeSaved => 'تم حفظ الطريق للاستخدام دون اتصال.';

  @override
  String get clearRecentTrips => 'مسح الرحلات الأخيرة';

  @override
  String get deleteItem => 'حذف';

  @override
  String get savePlace => 'حفظ المكان';

  @override
  String get nearestStationButton => 'أقرب محطة ليا';

  @override
  String get nearestStationsTitle => 'محطات قريبة مني';

  @override
  String get modeAll => 'الكل';

  @override
  String get locationServicesDisabled =>
      'فعّل خدمات الموقع أو اختر نقطة على الخريطة.';

  @override
  String get locationPositionUnavailable =>
      'تعذّر تحديد موقعك. اختر نقطة على الخريطة.';

  @override
  String get manualLocationTitle => 'اختيار موقع على الخريطة';

  @override
  String get manualLocationHint => 'اضغط على الخريطة لتحديد نقطة البداية.';

  @override
  String get noNearbyStations => 'لا توجد محطات تطابق وسيلة النقل المحددة.';

  @override
  String distanceEstimate(int meters) {
    return 'حوالي $meters م بخط مستقيم';
  }

  @override
  String walkingDuration(int minutes) {
    return 'حوالي $minutes دقيقة مشياً';
  }

  @override
  String get outsideWalkingRange => 'أبعد من مسافة المشي التي تفضلها';

  @override
  String arrivalNotification(String station) {
    return 'وصلت إلى $station.';
  }

  @override
  String get startWalking => 'امشِ إلى المحطة';

  @override
  String get stopWalking => 'إيقاف وضع المشي';

  @override
  String get startTripFromStation => 'ابدأ رحلة من هنا';

  @override
  String get showStationOnMap => 'عرض على الخريطة';

  @override
  String get stationRegionUnavailable =>
      'اختر محطة البداية يدويًا لتحديد منطقة المحطة.';

  @override
  String get mapTilesUnavailable =>
      'الخريطة غير متصلة، لكن المحطات والخطوط ما زالت ظاهرة.';

  @override
  String get aiModelComparisonTitle => 'مقارنة دقة التنبؤ بين النماذج';

  @override
  String get aiDashboardTitle => 'تحليلات الذكاء الاصطناعي';

  @override
  String get aiArrivalReportButton => 'القطر وصل فعلاً';

  @override
  String get aiChatWelcome =>
      'اكتب سؤالك باختصار، مثل: «من مغاغة لمطاي» أو «أقرب محطة ليا».';

  @override
  String get aiChatQuickNearest => 'أقرب محطة ليا';

  @override
  String get startJourney => 'ابدأ الرحلة';

  @override
  String get aiChatQuickCheapest => 'أرخص رحلة';

  @override
  String get aiChatQuickFastest => 'أسرع رحلة';

  @override
  String aiChatStationSuggestions(String query, String stations) {
    return 'لم أجد محطة «$query». هل تقصد: $stations؟';
  }

  @override
  String get aiChatNoFinalRoute =>
      'لم أجد رحلة موثقة بين هاتين المحطتين في بيانات الرحلات.';

  @override
  String get carbonImpactEmptyExplainer =>
      'سجّل رحلاتك لعرض عدد الرحلات والمسافة والمال الموفر وتأثيرك على انبعاثات ثاني أكسيد الكربون.';

  @override
  String get aiChatNeedRoute =>
      'قصدك تروح منين لفين؟ اكتب مكان البداية والوجهة.';

  @override
  String aiChatSinglePlaceDestination(String place) {
    return 'اعتبرت $place وجهتك. هتبدأ منين؟';
  }

  @override
  String aiChatCurrentPlaceNeedsDestination(String place) {
    return 'تمام، نقطة البداية $place. عايز تروح فين؟';
  }

  @override
  String aiChatNeedDestination(String place) {
    return 'تمام، نقطة البداية $place. اكتب وجهتك.';
  }

  @override
  String aiChatRouteEndpoints(String origin, String destination) {
    return 'البداية: $origin · الوجهة: $destination';
  }

  @override
  String get aiChatRouteDetailsUnavailable =>
      'لا أملك تفاصيل موثقة للخط والتبديل في هذا المسار.';

  @override
  String get aiChatClarifyFareOrTime => 'تقصد الأجرة ولا وقت الوصول؟';

  @override
  String get aiChatNearestLocationRequired =>
      'عشان أحدد أقرب محطة فعلًا، فعّل إذن الموقع واسمح للتطبيق بمعرفة موقعك الحالي.';

  @override
  String aiChatNearestStation(String station, String distance) {
    return 'أقرب محطة حسب بيانات التطبيق: $station، على بُعد نحو $distance متر بخط مستقيم.';
  }

  @override
  String get aiChatNearestUnavailable =>
      'لا أملك بيانات محطات موثقة كافية لتحديد أقرب محطة الآن.';

  @override
  String get aiChatLineStatusUnavailable =>
      'مفيش بيانات موثقة عن حالة الخط دلوقتي؛ مش هأكد إنه شغال أو أرشح بديل من غير بيانات موثوقة.';

  @override
  String get aiArrivalReportSuccess => 'شكرًا، تم إرسال بلاغ الوصول الفعلي.';

  @override
  String get aiArrivalReportFailure =>
      'تعذر إرسال البلاغ؛ تحقق من الاتصال وحاول مرة أخرى.';

  @override
  String get aiDelayReportButton => 'بلغ عن تأخير';

  @override
  String get aiDelayReportTitle => 'الإبلاغ عن تأخير القطار';

  @override
  String get aiDelayMinutesLabel => 'مدة التأخير بالدقائق';

  @override
  String get aiDelayReportSuccess => 'شكرًا، تم إرسال بلاغ التأخير.';

  @override
  String get aiReportSubmit => 'إرسال البلاغ';

  @override
  String aiBestModel(String model) {
    return 'أقل نسبة خطأ لهذه الفترة: $model';
  }

  @override
  String get aiTestPeriod => 'الاختبار';

  @override
  String get aiValidationPeriod => 'التحقق';

  @override
  String get aiForecastCapacityTitle => 'الطلب المتوقع مقابل السعة';

  @override
  String get aiForecastUnavailable => 'لم يُقدَّم ملف توقعات بالساعة أو السعة.';

  @override
  String aiForecastRunId(String runId) {
    return 'معرّف التشغيل: $runId';
  }

  @override
  String aiForecastModelVersion(String model, String version) {
    return 'النموذج: $model · $version';
  }

  @override
  String aiForecastGeneratedAt(String date) {
    return 'وقت الإنشاء: $date';
  }

  @override
  String aiForecastWape(String value) {
    return 'نسبة خطأ التنبؤ: $value';
  }

  @override
  String get aiForecastPredictionsTitle => 'التوقعات';

  @override
  String aiForecastLine(String lineId) {
    return 'الخط: $lineId';
  }

  @override
  String aiForecastTargetStart(String date) {
    return 'الوقت المستهدف: $date';
  }

  @override
  String aiForecastHorizonHours(String hours) {
    return 'أفق التوقع: $hours ساعات';
  }

  @override
  String aiForecastPredictedPassengers(String count) {
    return 'عدد الركاب المتوقع: $count';
  }

  @override
  String aiForecastCongestion(String level) {
    return 'مستوى الازدحام النسبي: $level';
  }

  @override
  String aiForecastConfidence(String value) {
    return 'الثقة: $value';
  }

  @override
  String get aiForecastRealBadge => 'بيانات حقيقية';

  @override
  String get aiForecastDisclaimer =>
      'مستويات الازدحام تقديرات نسبية، وليست قياساً للاشغال الحقيقي';

  @override
  String get aiForecastCongestionLow => 'منخفض';

  @override
  String get aiForecastCongestionMedium => 'متوسط';

  @override
  String get aiForecastCongestionHigh => 'مرتفع';

  @override
  String get aiHeatmapTitle => 'خريطة حرارية للطلب بالساعة';

  @override
  String get aiHourlyUnavailable =>
      'لا تتوفر بعد صفوف توقعات لكل خط ولكل ساعة.';

  @override
  String get aiRouteFilter => 'الخط';

  @override
  String get aiPeriodFilter => 'فترة التقييم';

  @override
  String aiTrainPeriod(String start, String end) {
    return 'فترة التدريب: $start – $end';
  }

  @override
  String aiPeakHour(String hour, String passengers) {
    return '$hour · $passengers راكب';
  }

  @override
  String aiAveragePerHour(String value) {
    return 'المتوسط في الساعة: $value';
  }

  @override
  String aiMaxHour(String value) {
    return 'أعلى قيمة في ساعة: $value';
  }

  @override
  String get comparisonTitle => 'الطريقة التقليدية مقابل ترانزيت سينك';

  @override
  String get transparencyTitle => 'شفافية البيانات';

  @override
  String get sourceBreakdownTitle => 'سجلات المواصلات حسب المصدر';

  @override
  String sourceCountPercent(String count, String percent) {
    return '$count سجل · $percent٪';
  }

  @override
  String get sourceBreakdownNote =>
      'النسب تعدّ حقل المصدر في سجلات المحطات والخطوط والطرق، ولا تمثل بيانات الركاب.';

  @override
  String get sourceLicenseTitle => 'المصادر والتراخيص';

  @override
  String get sourceAttribution => 'الإسناد';

  @override
  String get shareTrip => 'مشاركة الرحلة';

  @override
  String shareOrigin(String place) {
    return 'من: $place';
  }

  @override
  String shareDestination(String place) {
    return 'إلى: $place';
  }

  @override
  String shareModes(String modes) {
    return 'الوسائل: $modes';
  }

  @override
  String shareDuration(int minutes) {
    return 'المدة: $minutes دقيقة';
  }

  @override
  String shareImportCode(String code) {
    return 'رمز الاستيراد: $code';
  }

  @override
  String get importRoute => 'استيراد رمز طريق';

  @override
  String get routeCodeHint => 'الصق رمز الطريق.';

  @override
  String get invalidRouteCode => 'رمز الطريق غير صالح أو غير مدعوم.';

  @override
  String get routeImported => 'تم استيراد الطريق وحفظه للاستخدام دون اتصال.';

  @override
  String get routeAlreadySaved => 'هذا الطريق محفوظ بالفعل.';

  @override
  String get pasteRouteCode => 'لصق من الحافظة';

  @override
  String get pitchTitle => 'ترانزيت سينك في لمحة';

  @override
  String get pitchProblemTitle => 'المشكلة';

  @override
  String get pitchProblemBody =>
      'بيانات النقل متفرقة، ولا يتضمن الملف الحالي جداول رحلات مكتملة.';

  @override
  String get pitchSolutionTitle => 'الحل';

  @override
  String pitchBaseline(String model, String wape) {
    return 'أقوى خط أساس: $model · نسبة الخطأ $wape٪';
  }

  @override
  String pitchBestModel(String model, String wape) {
    return 'أفضل نموذج مُقيّم: $model · نسبة الخطأ $wape٪';
  }

  @override
  String pitchRelativeImprovement(String percent) {
    return 'انخفاض نسبة الخطأ مقارنة بأقوى خط أساس: $percent٪';
  }

  @override
  String get pitchNoComparison =>
      'لا تتوفر صفوف اختبار قابلة للمقارنة في ملفات النتائج.';

  @override
  String get pitchViewAi => 'عرض تحليلات الذكاء الاصطناعي';

  @override
  String get navPitch => 'العرض التقديمي';

  @override
  String get sourceUnknown => 'لم يُذكر المصدر';

  @override
  String get navMore => 'المزيد';

  @override
  String get carbonTitle => 'أثري الأخضر';

  @override
  String get carbonStraightLineEstimate => 'تقريبي (خط مستقيم)';

  @override
  String get carbonEstimateDisclaimer =>
      'التوفير المعروض محسوب من القيم الفعلية التي تدخلها بعد الرحلة.';

  @override
  String get carbonUnavailable => 'أدخل تفاصيل الرحلة الفعلية لحساب تأثيرها.';

  @override
  String carbonSavings(String amount) {
    return 'وفرت $amount كيلو من ثاني أكسيد الكربون';
  }

  @override
  String carbonAdded(String amount) {
    return 'انبعاثات إضافية تقديريًا مقارنة بسيارة خاصة: $amount كجم مكافئ من ثاني أكسيد الكربون';
  }

  @override
  String carbonTreeEquivalent(String count) {
    return 'ما يعادل امتصاص $count سنة-شجرة حضرية من ثاني أكسيد الكربون تقريبًا';
  }

  @override
  String get carbonRecordTitle => 'تسجيل رحلة مكتملة';

  @override
  String get carbonRecordConfirmation =>
      'أدخل المسافة والمدة الفعليتين، وأجرة التذكرة، وأجرة السيارة أو التاكسي للمسافة نفسها.';

  @override
  String get carbonRecordTrip => 'أتممت هذه الرحلة';

  @override
  String get carbonActualValuesHint =>
      'بعد انتهاء الرحلة، أدخل القيم الفعلية. لا نضع تقديرات مكان القيم الناقصة.';

  @override
  String get carbonActualDistance => 'المسافة الفعلية (كم)';

  @override
  String get carbonActualDuration => 'وقت الرحلة الفعلي (دقيقة)';

  @override
  String get carbonTicketFare => 'أجرة التذكرة المدفوعة (جنيه)';

  @override
  String get carbonAlternativeFareInput =>
      'أجرة السيارة أو التاكسي للمسافة نفسها (جنيه)';

  @override
  String get carbonSaveCompletedTrip => 'احفظ تأثير الرحلة';

  @override
  String carbonMoneySaved(String amount) {
    return 'وفّرت مقارنة بالسيارة أو التاكسي: $amount جنيه';
  }

  @override
  String carbonMoneyExtra(String amount) {
    return 'دفعت $amount جنيه أكثر من أجرة السيارة أو التاكسي';
  }

  @override
  String carbonCo2Saved(String amount) {
    return 'وفّرت $amount كجم من ثاني أكسيد الكربون';
  }

  @override
  String get carbonCo2Unavailable =>
      'لا يمكن حساب توفير ثاني أكسيد الكربون لهذا النوع لعدم توفر معامل انبعاثات موثّق له.';

  @override
  String carbonTripDuration(String minutes) {
    return 'وقت الرحلة: $minutes دقيقة';
  }

  @override
  String carbonTicketPaid(String amount) {
    return 'أجرة التذكرة: $amount جنيه';
  }

  @override
  String carbonAlternativeFare(String amount) {
    return 'مقارنة السيارة أو التاكسي: $amount جنيه';
  }

  @override
  String get carbonPositiveValueRequired => 'أدخل رقمًا أكبر من صفر.';

  @override
  String get carbonFareValueRequired => 'أدخل أجرة صحيحة تساوي صفرًا أو أكثر.';

  @override
  String get carbonDurationValueRequired => 'أدخل عددًا صحيحًا من الدقائق.';

  @override
  String get carbonRecordSuccess => 'أُضيفت الرحلة إلى أثرك الأخضر على الجهاز.';

  @override
  String get carbonAlreadyRecorded => 'تم تسجيل هذه الرحلة من قبل.';

  @override
  String get carbonRecordFailure =>
      'تعذّر حفظ الرحلة محليًا. تحقّق من مساحة الجهاز وحاول مرة أخرى.';

  @override
  String get carbonLedgerError => 'تعذّرت قراءة بيانات أثرك الأخضر المحلية.';

  @override
  String get carbonHowCalculated => 'كيف نحسب التقدير؟';

  @override
  String get carbonFormula =>
      'التوفير المالي = أجرة السيارة أو التاكسي − أجرة التذكرة. توفير ثاني أكسيد الكربون = المسافة الفعلية × (معامل السيارة − معامل وسيلة النقل).';

  @override
  String get carbonFactorsSource =>
      'يستخدم تقدير ثاني أكسيد الكربون معاملات الانبعاثات لكل راكب/كم من الجهات الحكومية البريطانية لعام ٢٠٢٤.';

  @override
  String get carbonImpactTitle => 'أثري الأخضر';

  @override
  String get myImpactTitle => 'تأثيري';

  @override
  String get communityImpactTitle => 'تأثيرنا';

  @override
  String get myImpactCo2Saved => 'انبعاثات ثاني أكسيد الكربون التي وفرتها';

  @override
  String myImpactCo2Amount(String amount) {
    return '$amount كجم من ثاني أكسيد الكربون';
  }

  @override
  String carbonJourneyCount(String count) {
    return '$count رحلة مسجلة';
  }

  @override
  String carbonDistanceTotal(String amount) {
    return 'إجمالي المسافة: $amount كم';
  }

  @override
  String carbonShareText(String amount) {
    return 'وفرت $amount كيلو من ثاني أكسيد الكربون مع ترانزيت سينك';
  }

  @override
  String get carbonShareAction => 'شارك تأثيرك';

  @override
  String myImpactShareText(String savedEgp, String tripCount, String co2Saved) {
    return 'وفرت $savedEgp جنيهًا، وقمت بـ$tripCount رحلة، ووفرت $co2Saved كجم من ثاني أكسيد الكربون مع ترانزيت سينك';
  }

  @override
  String carbonTotal(String amount) {
    return 'صافي الأثر التقديري المسجل: $amount كجم مكافئ من ثاني أكسيد الكربون';
  }

  @override
  String get carbonImpactEmpty => 'لا توجد رحلات مسجلة حتى الآن.';

  @override
  String get cityCarbonTitle => 'الأثر الأخضر للمدينة';

  @override
  String get feedbackStationsUnavailable =>
      'بيانات محطات الرحلة دي غير متاحة، لذلك لا يمكن إرسال التقييم.';

  @override
  String nearestStationOutOfRange(String distance) {
    return 'أقرب محطة تبعد $distance كم، أي أكثر من نطاق التغطية البالغ 10 كم. قد تكون بيانات المحطات غير مكتملة.';
  }

  @override
  String get chooseStationManually => 'اختار محطة يدوياً';

  @override
  String get helpAddYourStation => 'ساعدنا نضيف محطتك';

  @override
  String get helpAddStationOpenFailed =>
      'تعذر فتح خرائط الشوارع المفتوحة. حاول مرة أخرى لاحقاً.';

  @override
  String get fakeCallMenuTitle => 'مكالمة وهمية';

  @override
  String get fakeCallMenuSubtitle => 'اضغط للاتصال الوهمي';

  @override
  String get fakeCallEmergencyButton => 'مكالمة وهمية للطوارئ';

  @override
  String get safetyTitle => 'الأمان';

  @override
  String get fakeCallButton => 'مكالمة مساعدة';

  @override
  String get fakeCallSetupTitle => 'إعداد مكالمة مجدولة';

  @override
  String get fakeCallSetupHint =>
      'اختيار اسم المتصل ووقت المكالمة. تُحفظ الإعدادات على هذا الجهاز.';

  @override
  String get fakeCallCallerName => 'اسم المتصل';

  @override
  String get fakeCallDelay => 'التأخير بالثواني';

  @override
  String get fakeCallDelayRangeHint => 'المدة من ثانية واحدة إلى 3600 ثانية.';

  @override
  String get fakeCallStart => 'بدء العد التنازلي';

  @override
  String fakeCallCountdown(int seconds) {
    return 'باقي $seconds ثانية على المكالمة.';
  }

  @override
  String get fakeCallIncoming => 'مكالمة واردة';

  @override
  String get fakeCallAnswer => 'قبول';

  @override
  String get fakeCallDecline => 'رفض';

  @override
  String get fakeCallEnd => 'إنهاء المكالمة';

  @override
  String fakeCallDuration(String time) {
    return 'مدة المكالمة: $time';
  }

  @override
  String get fakeCallBackgroundNotice =>
      'انتهى مؤقت المكالمة المحددة أثناء وجود التطبيق في الخلفية. لم يُرسل أي إشعار للنظام.';

  @override
  String get fakeCallNameRequired => 'اسم المتصل مطلوب.';

  @override
  String get fakeCallDefaultName => 'اتصال وارد';

  @override
  String get fakeCallDelayInvalid =>
      'يرجى إدخال مدة من ثانية واحدة إلى 3600 ثانية.';

  @override
  String get fakeCallSaveError => 'تعذّر حفظ إعدادات المكالمة على هذا الجهاز.';

  @override
  String get meetingPointTitle => 'نقطة التقابل';

  @override
  String get meetingPointIntro =>
      'حدد موقعي البداية ووقت المغادرة. التقديرات تقريبية وتعتمد على المشي بخط مستقيم فقط.';

  @override
  String get meetingPointFirst => 'الموقع الأول';

  @override
  String get meetingPointSecond => 'الموقع الثاني';

  @override
  String get meetingPointLocationNotSet => 'لم يُحدد موقع بعد.';

  @override
  String get meetingPointMyLocation => 'استخدام موقعي الحالي';

  @override
  String get meetingPointSelectMap => 'اختيار من الخريطة';

  @override
  String get meetingPointCodeLabel => 'رمز موقع للمشاركة';

  @override
  String get meetingPointCodeHint => 'أدخل الرمز الذي شاركه الطرف الآخر';

  @override
  String get meetingPointCodeApply => 'استخدام الرمز';

  @override
  String get meetingPointCodeShare => 'مشاركة رمز الموقع المحدد';

  @override
  String get meetingPointCodeCopied => 'نُسخ رمز الموقع.';

  @override
  String get meetingPointCodeInvalid =>
      'رمز الموقع غير صالح. تحقق منه وحاول مجددًا.';

  @override
  String get meetingPointMissingFirst => 'حدد الموقع الأول للمتابعة.';

  @override
  String get meetingPointMissingBoth => 'حدد الموقعين قبل حساب الاقتراحات.';

  @override
  String get meetingPointDeparture => 'وقت المغادرة';

  @override
  String get meetingPointChooseDeparture => 'تغيير وقت المغادرة';

  @override
  String get meetingPointFind => 'حساب أفضل نقاط التقابل';

  @override
  String get meetingPointNoStations =>
      'لا توجد محطات بإحداثيات موثوقة قرب نقطتي البداية؛ لا يمكن حساب اقتراح.';

  @override
  String get meetingPointStationsUnavailable =>
      'تعذر تحميل قائمة المحطات المحددة.';

  @override
  String get meetingPointApproximate => 'تقدير تقريبي للمشي بخط مستقيم';

  @override
  String get meetingPointWalkOnly => 'يُعرض وقت المشي فقط.';

  @override
  String get meetingPointMapFirst => 'الموقع الأول';

  @override
  String get meetingPointMapSecond => 'الموقع الثاني';

  @override
  String get meetingPointMapStation => 'محطة التقابل';

  @override
  String meetingPointArrivalFirst(String time) {
    return 'وصول الموقع الأول المتوقع: $time';
  }

  @override
  String meetingPointArrivalSecond(String time) {
    return 'وصول الموقع الثاني المتوقع: $time';
  }

  @override
  String meetingPointWaiting(int minutes) {
    return 'فرق الانتظار المتوقع: $minutes دقيقة';
  }

  @override
  String meetingPointLatest(String time) {
    return 'آخر وقت وصول متوقع: $time';
  }

  @override
  String get meetingPointShareSuggestion => 'مشاركة الاقتراح عبر واتساب';

  @override
  String get meetingPointCopySuggestion => 'نسخ الرسالة';

  @override
  String get meetingPointWhatsAppUnavailable =>
      'تعذّر فتح واتساب. يمكن نسخ الرسالة ومشاركتها يدويًا.';

  @override
  String get meetingPointCopySuccess => 'نُسخت الرسالة.';

  @override
  String get meetingPointCopyFailure => 'تعذّر نسخ الرسالة.';

  @override
  String meetingPointShareText(String station, String arrival) {
    return 'اقتراح نقطة تقابل: $station\nوقت الوصول المتوقع: $arrival\nالتقدير تقريبي ويعتمد على المشي فقط.';
  }

  @override
  String get safeTripMode => 'ترتيب الرحلات حسب تقدير السلامة';

  @override
  String get safeTripModeHint =>
      'ترتيب تقريبي يعتمد على المشي ووقت المغادرة ومصدر المحطة؛ لا يضمن السلامة.';

  @override
  String safetyScoreLabel(int score) {
    return 'تقدير السلامة: $score/100';
  }

  @override
  String get safetyConfidenceHigh => 'ثقة عالية';

  @override
  String get safetyConfidenceMedium => 'ثقة متوسطة';

  @override
  String get safetyConfidenceLow => 'ثقة منخفضة';

  @override
  String get safetyDisclaimer =>
      'هذا مؤشر تقديري من البيانات المتاحة، وليس ضمانًا للسلامة.';

  @override
  String get safetyUnavailableDetails =>
      'يتعذر تحميل تقييم السائق والإضاءة الحية دون بيانات موثوقة من الخادم.';

  @override
  String get safetyFactorWalking => 'المشي إلى أقرب محطة';

  @override
  String get safetyFactorTime => 'وقت المغادرة';

  @override
  String get safetyFactorStation => 'مصدر المحطات المحددة';

  @override
  String get safetyFactorLighting => 'إضاءة المحطات المحددة';

  @override
  String get safetyUnknown => 'غير معروف';

  @override
  String safetyWalkingDistance(int meters) {
    return '$meters م';
  }

  @override
  String get safetyDaytime => 'نهار';

  @override
  String get safetyNight => 'ليل';

  @override
  String get safetyLit => 'مذكور أنها مضاءة في البيانات';

  @override
  String get safetyUnlit => 'مذكور أنها غير مضاءة في البيانات';

  @override
  String get safetyStationSources => 'مصادر بيانات المحطات';

  @override
  String get feedbackTitle => 'تقييم رحلة حديثة';

  @override
  String get feedbackMenuTitle => 'الملاحظات';

  @override
  String get feedbackOpenForm => 'تقييم رحلة';

  @override
  String get feedbackLatestTrip => 'آخر رحلة';

  @override
  String get feedbackAdminTitle => 'ملاحظات الركاب';

  @override
  String get feedbackIntro => 'يتم إرسال التقييم إلى الإدارة.';

  @override
  String get feedbackChooseTrip => 'اختيار رحلة من السجل';

  @override
  String get feedbackNoRecentTrips => 'لا توجد رحلات حديثة لتقييمها.';

  @override
  String get feedbackTripUnavailable =>
      'لا توجد تفاصيل محطة موثقة لهذه الرحلة.';

  @override
  String get feedbackRating => 'تقييم الرحلة من نجمة إلى خمس نجوم';

  @override
  String feedbackRatingLabel(int rating) {
    return 'تقييم $rating من 5';
  }

  @override
  String get feedbackDriverQuestion => 'هل كان السائق جيدًا؟';

  @override
  String get feedbackDriverGood => 'نعم';

  @override
  String get feedbackDriverNo => 'لا';

  @override
  String get feedbackDriverNotApplicable => 'لا ينطبق';

  @override
  String get feedbackIssueQuestion => 'هل توجد مشكلة؟';

  @override
  String get feedbackIssueCrowded => 'ازدحام';

  @override
  String get feedbackIssueReckless => 'قيادة متهورة';

  @override
  String get feedbackIssueAirConditioning => 'التكييف';

  @override
  String get feedbackIssueDarkStation => 'محطة مظلمة';

  @override
  String get feedbackIssueNewRoute => 'اقتراح خط جديد';

  @override
  String get feedbackAffectedStation => 'المحطة المرتبطة بالملاحظة';

  @override
  String get feedbackLineOptional => 'الخط (اختياري)';

  @override
  String get feedbackLineUnknown => '—';

  @override
  String get feedbackNote => 'ملاحظة قصيرة (اختياري)';

  @override
  String get feedbackNoteHint => 'اكتب تفاصيل مختصرة دون معلومات شخصية.';

  @override
  String get feedbackSubmit => 'حفظ الملاحظة';

  @override
  String get feedbackLocalNotice =>
      'إذا تعذر الإرسال الآن، سيُحفظ التقييم على الجهاز ويُرسل عند عودة الاتصال.';

  @override
  String get feedbackSavedWaiting => 'تم حفظ ملاحظتك وستُرسل عند توفر الخدمة.';

  @override
  String get feedbackSaveFailure => 'تعذّر حفظ الملاحظة على هذا الجهاز.';

  @override
  String get feedbackSubmitFailure =>
      'تم حفظ التقييم على هذا الجهاز، لكن تعذّر إرساله إلى الإدارة.';

  @override
  String get feedbackSubmitted => 'تم إرسال التقييم بنجاح.';

  @override
  String get adminRatingsTitle => 'تقييمات الرحلات';

  @override
  String get adminPassengerRatingsTitle => 'التقييمات';

  @override
  String get adminRatingsEmpty => 'لا توجد تقييمات مرسلة بعد.';

  @override
  String get adminRatingTripLabel => 'الرحلة';

  @override
  String get adminRatingDateLabel => 'تاريخ الإرسال';

  @override
  String get adminRatingUserLabel => 'الراكب';

  @override
  String get feedbackUserLabel => 'معرّف المستخدم';

  @override
  String get feedbackFilters => 'تصفية الملاحظات';

  @override
  String get feedbackFilterAll => 'الكل';

  @override
  String get feedbackFilterIssue => 'نوع المشكلة';

  @override
  String get feedbackFilterRegion => 'المنطقة';

  @override
  String get feedbackFilterLine => 'الخط';

  @override
  String get feedbackNoMatches => 'لا توجد ملاحظات تطابق عوامل التصفية.';

  @override
  String get feedbackNoMapCoordinates =>
      'لا تتوفر إحداثيات محطات موثوقة لعرض هذه الملاحظات على الخريطة.';

  @override
  String feedbackAlertTitle(String issue, int count) {
    return 'تكررت مشكلة $issue في $count ملاحظات';
  }

  @override
  String feedbackAlertGroup(String region, String line) {
    return 'المنطقة: $region · الخط: $line';
  }

  @override
  String get trustedContactsTitle => 'جهات اتصال موثوقة';

  @override
  String get trustedContactsLocalNotice =>
      'تُحفظ الأسماء والأرقام محليًا على هذا الجهاز ولا تُرسل إلى الخادم.';

  @override
  String get trustedContactsConsentNeeded =>
      'تتطلب إضافة جهة اتصال موافقة صريحة.';

  @override
  String get trustedContactsConsentGranted =>
      'الموافقة مفعّلة؛ البيانات محفوظة محليًا فقط.';

  @override
  String get trustedContactsConsentTitle => 'الموافقة على حفظ جهات الاتصال';

  @override
  String get trustedContactsConsentDescription =>
      'بالموافقة، يُحفظ الاسم والرقم على هذا الجهاز لاستخدامهما عند فتح واتساب. لا تُرسل رسالة تلقائيًا، ويمكن سحب الموافقة لحذف البيانات.';

  @override
  String get trustedContactsConsentAgree => 'أوافق';

  @override
  String get trustedContactsAdd => 'إضافة جهة اتصال';

  @override
  String get trustedContactsEmpty => 'لا توجد جهات اتصال بعد.';

  @override
  String get trustedContactsRevoke => 'سحب الموافقة وحذف البيانات';

  @override
  String get trustedContactsRevokeTitle => 'سحب الموافقة؟';

  @override
  String get trustedContactsRevokeConfirmation =>
      'سيؤدي ذلك إلى حذف كل جهات الاتصال المحفوظة على هذا الجهاز.';

  @override
  String get trustedContactsName => 'الاسم';

  @override
  String get trustedContactsPhone => 'رقم الهاتف';

  @override
  String get trustedContactsNameRequired => 'الاسم مطلوب.';

  @override
  String get trustedContactsPhoneInvalid =>
      'رقم دولي مطلوب (من 8 إلى 15 رقمًا).';

  @override
  String get trustedContactsDuplicate => 'هذا الرقم محفوظ بالفعل.';

  @override
  String get trustedContactsEdit => 'تعديل';

  @override
  String get trustedContactsDelete => 'حذف';

  @override
  String get trustedContactsDeleteTitle => 'حذف جهة الاتصال؟';

  @override
  String get trustedContactsDeleteConfirmation =>
      'سيُحذف الاسم والرقم المحفوظان على هذا الجهاز.';

  @override
  String get trustedContactsSave => 'حفظ';

  @override
  String get trustedContactsSaveError =>
      'تعذّر حفظ جهات الاتصال على هذا الجهاز.';

  @override
  String get safeTripTitle => 'متابعة الوصول بأمان';

  @override
  String get safeTripLocalLocationNotice =>
      'يُتحقق من الموقع محليًا أثناء فتح هذه الشاشة فقط.';

  @override
  String get safeTripManualSendNotice =>
      'تُفتح الرسالة في واتساب، ولا تُرسل إلا بعد الضغط على زر الإرسال. الإرسال التلقائي غير مفعّل.';

  @override
  String get safeTripDestinationUnavailable =>
      'لا تتوفر إحداثيات موثوقة للوجهة في بيانات المحطات.';

  @override
  String get safeTripStartTracking => 'بدء متابعة الوصول';

  @override
  String get safeTripStopTracking => 'إيقاف المتابعة';

  @override
  String safeTripTracking(int minutes) {
    return 'بدأت المتابعة. المدة المتوقعة: $minutes دقيقة؛ يظهر تنبيه بعد مهلة إضافية قدرها 15 دقيقة.';
  }

  @override
  String safeTripArrived(String destination) {
    return 'تم الوصول إلى $destination. يمكن فتح رسالة للاطمئنان.';
  }

  @override
  String get safeTripLatePrompt =>
      'انتهى الوقت المتوقع مع مهلة إضافية قدرها 15 دقيقة. يمكن فتح رسالة للاطمئنان.';

  @override
  String get safeTripRecipient => 'جهة الاتصال المستلمة';

  @override
  String get safeTripNoNumber => 'اختيار مستلم في واتساب';

  @override
  String get safeTripOpenWhatsApp => 'فتح واتساب';

  @override
  String get safeTripWhatsAppUnavailable =>
      'تعذّر فتح واتساب. يمكن نسخ الرسالة وإرسالها يدويًا.';

  @override
  String get safeTripCopyMessage => 'نسخ الرسالة';

  @override
  String get safeTripMessageCopied => 'نُسخت الرسالة.';

  @override
  String get safeTripCopyFailure => 'تعذّر نسخ الرسالة.';

  @override
  String get safeTripLocationUnavailable =>
      'تعذّر تحديد الموقع. يلزم إذن الموقع وتفعيل الخدمة قبل إعادة المحاولة.';

  @override
  String get safeTripArrivalMessage => 'وصلت بالسلامة ✅';

  @override
  String get safeTripLateMessage => 'لسه في الطريق، وكل شيء بخير.';

  @override
  String get adminStationsLabel => 'المحطات';

  @override
  String get adminUsersLabel => 'المستخدمون';

  @override
  String get adminSettingsTitle => 'إعدادات الإدارة';

  @override
  String get adminCairoMetroStations => 'محطات مترو القاهرة';

  @override
  String get adminAddRealStation => 'إضافة محطة حقيقية';

  @override
  String get adminEditStation => 'تعديل المحطة';

  @override
  String get adminDeleteStationTitle => 'حذف المحطة؟';

  @override
  String get adminRealStationName => 'اسم المحطة الحقيقي';

  @override
  String get adminEnterStationName => 'أدخل اسم المحطة';

  @override
  String get adminMetroLine => 'خط المترو';

  @override
  String get adminNoStations => 'لا توجد محطات بعد.';

  @override
  String get adminRealStationsLabel => 'محطات حقيقية';

  @override
  String get adminMetroLinesLabel => 'خطوط المترو';

  @override
  String get adminNoUsers => 'لم تُربط حسابات المستخدمين بالخادم بعد.';

  @override
  String get adminServerAdminToken => 'رمز دخول الخادم للإدارة';

  @override
  String get adminServerAdminTokenHelp => 'أدخل رمز المشرف المُعدّ على الخادم.';

  @override
  String get adminInvalidCredentials => 'بيانات دخول الإدارة غير صحيحة';

  @override
  String get adminFirebaseInitializing => 'جارٍ تهيئة الخدمة...';

  @override
  String get adminFirebaseInitializationFailed =>
      'تعذرت تهيئة الخدمة. راجع إعدادات التطبيق ثم أعد تحميل الصفحة.';

  @override
  String get adminServerUnavailable =>
      'تعذر الاتصال بخادم الإدارة. تحقق من الاتصال وحاول مجددًا.';

  @override
  String get homeUrbanTransitButton => 'خطوط المترو ووسائل النقل الكهربائي';

  @override
  String get stationDetailsTitle => 'تفاصيل المحطة';

  @override
  String get stationNoConfirmedDetails => 'لا توجد تفاصيل مؤكدة لهذه المحطة.';

  @override
  String get stationCoordinatePending => 'إحداثي قيد المراجعة';

  @override
  String get stationOpenMap => 'افتح على الخريطة';

  @override
  String get stationOfficialSchedules => 'مواعيد ثابتة من جدول الهيئة';

  @override
  String get stationUnverifiedSchedule => 'موعد غير موثق من مصدر رسمي';

  @override
  String get stationDetailsLoadError => 'تعذر تحميل بيانات المحطة حالياً.';

  @override
  String get stationAddress => 'العنوان';

  @override
  String get stationAreaCity => 'المنطقة / المدينة';

  @override
  String get stationNearbyLandmark => 'أقرب معلم';

  @override
  String get stationUnavailableData => 'غير متوفر في البيانات الحالية';

  @override
  String get stationCoordinates => 'الإحداثيات';

  @override
  String get stationSchedulesTitle => 'مواعيد القطارات';

  @override
  String stationTrainNumber(String number) {
    return 'قطار $number';
  }

  @override
  String get stationNoSchedules => 'لا توجد مواعيد موثقة لهذه المحطة حالياً.';

  @override
  String get stationSchedulesLoadError => 'تعذر تحميل مواعيد القطارات حالياً.';

  @override
  String get stationCountryName => 'مصر';

  @override
  String get currencyEgpShort => 'ج.م';

  @override
  String get weekdaySunday => 'الأحد';

  @override
  String get weekdayMonday => 'الاثنين';

  @override
  String get weekdayTuesday => 'الثلاثاء';

  @override
  String get weekdayWednesday => 'الأربعاء';

  @override
  String get weekdayThursday => 'الخميس';

  @override
  String get weekdayFriday => 'الجمعة';

  @override
  String get weekdaySaturday => 'السبت';

  @override
  String get listSeparator => '، ';

  @override
  String get urbanTransitTitle => 'المترو والنقل الكهربائي';

  @override
  String get urbanTransitLoadError => 'تعذر تحميل بيانات الخطوط.';

  @override
  String get urbanTransitLine => 'الخط';

  @override
  String get fromStation => 'من محطة';

  @override
  String get toStation => 'إلى محطة';

  @override
  String get nearbyStationDetails => 'تفاصيل المحطة';

  @override
  String stationPickerFoundCount(String count) {
    return 'تم العثور على $count محطة';
  }

  @override
  String get navigationBack => 'رجوع';

  @override
  String get urbanTransitChooseRoute => 'اختر وسيلة النقل والخط ومحطتي الرحلة';

  @override
  String get urbanTransitNoLines => 'لا توجد خطوط متاحة';

  @override
  String get urbanTransitStationCount => 'عدد المحطات';

  @override
  String get urbanTransitNoVerifiedData => 'لا توجد بيانات موثقة لهذه الوسيلة.';

  @override
  String get urbanTransitChooseDifferentStations => 'اختر محطتين مختلفتين';

  @override
  String get urbanTransitCoordinates => 'الإحداثيات';

  @override
  String get urbanTransitFare => 'السعر';

  @override
  String get urbanTransitPounds => 'جنيه';

  @override
  String get urbanTransitFirstTrip => 'أول رحلة';

  @override
  String get urbanTransitLastTrip => 'آخر رحلة';

  @override
  String get urbanTransitPeakFrequency => 'التكرار وقت الذروة';

  @override
  String get urbanTransitOffPeakFrequency => 'التكرار خارج الذروة';

  @override
  String urbanTransitEveryMinutes(String count) {
    return 'كل $count دقيقة';
  }

  @override
  String urbanTransitStationCountValue(String count) {
    return '$count محطة';
  }

  @override
  String get adminOverviewLoading => 'جارٍ تحميل بيانات لوحة التحكم...';

  @override
  String adminStationSaved(String name) {
    return 'تم حفظ $name بنجاح';
  }

  @override
  String get adminStationSaveError => 'تعذر حفظ المحطة.';

  @override
  String get adminAddStationTitle => 'إضافة محطة';

  @override
  String get adminLatitudeOptional => 'خط العرض (اختياري)';

  @override
  String get adminLongitudeOptional => 'خط الطول (اختياري)';

  @override
  String get adminSaving => 'جارٍ الحفظ...';

  @override
  String get adminFareSaved => 'تم حفظ السعر بنجاح';

  @override
  String get adminFareSaveError => 'تعذر حفظ السعر.';

  @override
  String get adminAddTrainFareTitle => 'إضافة سعر قطار';

  @override
  String get adminLoadingStations => 'جارٍ تحميل المحطات...';

  @override
  String get adminFarePriceLabel => 'السعر بالجنيه';

  @override
  String get adminFareDateLabel => 'التاريخ';

  @override
  String get adminDateFormatHint => 'سنة-شهر-يوم';

  @override
  String get adminSaveFare => 'حفظ السعر';

  @override
  String get adminMissingCoordsTitle => 'الإحداثيات الناقصة';

  @override
  String adminMissingCoordsProgress(String completed, String total) {
    return '$completed / $total مكتمل';
  }

  @override
  String get adminMissingCoordsEmpty => 'لا توجد محطات أخرى بإحداثيات ناقصة.';

  @override
  String get adminAddCoordinate => 'أضف إحداثي';

  @override
  String get adminStationNameRequired => 'اسم المحطة مطلوب';

  @override
  String get adminTransportModeInvalid => 'وسيلة النقل غير صحيحة';

  @override
  String get adminCityInvalid => 'المدينة غير صحيحة';

  @override
  String get adminSourceInvalid => 'المصدر غير صحيح';

  @override
  String get adminLatitudeInvalid => 'يجب أن يكون خط العرض داخل مصر (22–32)';

  @override
  String get adminLongitudeInvalid => 'يجب أن يكون خط الطول داخل مصر (24–36)';

  @override
  String get adminCoordinatesBothRequired => 'أدخل خط العرض والطول معًا';

  @override
  String get adminFareSelectStations => 'اختر محطتي البداية والنهاية';

  @override
  String get adminFareDifferentStations => 'يجب أن تختلف محطتا القيام والوصول';

  @override
  String get adminFarePriceRange => 'السعر يجب أن يكون أكبر من 0 وحتى 1000';

  @override
  String get adminFareDateInvalid => 'صيغة التاريخ غير صحيحة (سنة-شهر-يوم)';

  @override
  String get adminCityMinya => 'المنيا';

  @override
  String get adminCityCairo => 'القاهرة';

  @override
  String get adminCityGiza => 'الجيزة';

  @override
  String get adminCityAlexandria => 'الإسكندرية';

  @override
  String get adminCityAssiut => 'أسيوط';

  @override
  String get adminCitySohag => 'سوهاج';

  @override
  String get adminCityQena => 'قنا';

  @override
  String get adminCityLuxor => 'الأقصر';

  @override
  String get adminCityAswan => 'أسوان';

  @override
  String get adminCityBeniSuef => 'بني سويف';

  @override
  String get adminCityFaiyum => 'الفيوم';

  @override
  String get adminRegionGreaterCairo => 'إقليم القاهرة الكبرى';

  @override
  String get adminRegionAlexandria => 'إقليم الإسكندرية';

  @override
  String get adminRegionDelta => 'إقليم الدلتا';

  @override
  String get adminRegionCanalSinai => 'إقليم القناة وسيناء';

  @override
  String get adminRegionNorthUpperEgypt => 'إقليم شمال الصعيد';

  @override
  String get adminRegionSouthUpperEgyptRedSea =>
      'إقليم جنوب الصعيد والبحر الأحمر';

  @override
  String get adminRegionMatrouh => 'إقليم مطروح';

  @override
  String get governorateCairo => 'القاهرة';

  @override
  String get governorateGiza => 'الجيزة';

  @override
  String get governorateQalyubia => 'القليوبية';

  @override
  String get governorateAlexandria => 'الإسكندرية';

  @override
  String get governorateAlexandriaDemo =>
      'الإسكندرية (تجريبي - بيانات تقديرية)';

  @override
  String get governorateBeheira => 'البحيرة';

  @override
  String get governorateMatrouh => 'مطروح';

  @override
  String get governorateDakahlia => 'الدقهلية';

  @override
  String get governorateSharqia => 'الشرقية';

  @override
  String get governorateGharbia => 'الغربية';

  @override
  String get governorateMonufia => 'المنوفية';

  @override
  String get governorateKafrElSheikh => 'كفر الشيخ';

  @override
  String get governorateDamietta => 'دمياط';

  @override
  String get governoratePortSaid => 'بورسعيد';

  @override
  String get governorateIsmailia => 'الإسماعيلية';

  @override
  String get governorateSuez => 'السويس';

  @override
  String get governorateNorthSinai => 'شمال سيناء';

  @override
  String get governorateSouthSinai => 'جنوب سيناء';

  @override
  String get governorateRedSea => 'البحر الأحمر';

  @override
  String get governorateFayoum => 'الفيوم';

  @override
  String get governorateBeniSuef => 'بني سويف';

  @override
  String get governorateMinya => 'المنيا';

  @override
  String get governorateAssiut => 'أسيوط';

  @override
  String get governorateSohag => 'سوهاج';

  @override
  String get governorateQena => 'قنا';

  @override
  String get governorateLuxor => 'الأقصر';

  @override
  String get governorateAswan => 'أسوان';

  @override
  String get governorateNewValley => 'الوادي الجديد';

  @override
  String get adminLinesAdd => 'إضافة خط';

  @override
  String get adminLinesEdit => 'تعديل الخط';

  @override
  String get adminLinesDelete => 'حذف الخط';

  @override
  String get adminLinesEmpty => 'لا توجد خطوط';

  @override
  String get adminLineName => 'اسم الخط';

  @override
  String get adminLineColor => 'اللون';

  @override
  String get adminLineActive => 'نشط';

  @override
  String get adminOperationFailed =>
      'تعذر إكمال العملية. تحقق من الاتصال وحاول مرة أخرى.';

  @override
  String get adminRegion => 'الإقليم';

  @override
  String get adminGovernorate => 'المحافظة';

  @override
  String get adminLatitude => 'خط العرض';

  @override
  String get adminLongitude => 'خط الطول';

  @override
  String get adminOrder => 'الترتيب';

  @override
  String get adminCoordinatesUnverifiedEstimate => 'غير موثق - تقديري';

  @override
  String get adminNoMatchingStations => 'لا توجد محطات مطابقة';

  @override
  String get adminOpenDuplicates => 'المحطات المكررة';

  @override
  String get adminExactCoordinatesRequired => 'أدخل إحداثيات المحطة الدقيقة';

  @override
  String get adminTrainDeleteRouteTitle => 'حذف رحلة القطار';

  @override
  String adminTrainDeleteRouteConfirm(String number) {
    return 'هل تريد حذف القطار رقم $number؟';
  }

  @override
  String get adminTrainAddRoute => 'إضافة رحلة';

  @override
  String get adminTrainSearchNumber => 'بحث برقم القطار';

  @override
  String get adminTrainNoMatches => 'لا توجد رحلات مطابقة للفلاتر.';

  @override
  String get adminTrainRouteColumn => 'من ← إلى';

  @override
  String get adminTrainNumberColumn => 'رقم القطار';

  @override
  String get adminTrainTypeColumn => 'النوع';

  @override
  String get adminTrainClassColumn => 'الدرجة';

  @override
  String get adminTrainDepartureColumn => 'القيام';

  @override
  String get adminTrainArrivalColumn => 'الوصول';

  @override
  String get adminTrainDurationColumn => 'المدة';

  @override
  String get adminTrainFareColumn => 'السعر';

  @override
  String get adminTrainStopsColumn => 'التوقفات';

  @override
  String get adminTrainAcColumn => 'مكيف';

  @override
  String get adminTrainStatusColumn => 'الحالة';

  @override
  String get adminTrainActionsColumn => 'إجراءات';

  @override
  String get adminTrainDataLoadError => 'تعذر تحميل بيانات القطارات.';

  @override
  String get adminTrainFirebaseUnavailable =>
      'الخدمة غير مهيأة؛ لم يتم تنفيذ العملية.';

  @override
  String get adminTrainSaveError => 'تعذر حفظ الرحلة. تحقق من الاتصال.';

  @override
  String get adminTrainDeleteError => 'تعذر حذف الرحلة. تحقق من الاتصال.';

  @override
  String get adminTrainSaved => 'تم حفظ رحلة القطار.';

  @override
  String get adminTrainEstimated => 'تقديري';

  @override
  String get adminTrainVerifiedViaEnr => 'موثق عبر هيئة السكك الحديدية';

  @override
  String get adminTrainActive => 'نشط';

  @override
  String get adminTrainInactive => 'متوقف';

  @override
  String get adminTrainEdit => 'تعديل';

  @override
  String get adminTrainDraftHidden => 'مسودة - مخفية';

  @override
  String get adminTrainAcYes => 'نعم';

  @override
  String get adminTrainAcNo => 'لا';

  @override
  String get adminTrainFormAddTitle => 'إضافة رحلة قطار';

  @override
  String get adminTrainFormEditTitle => 'تعديل رحلة قطار';

  @override
  String get adminTrainFromStationId => 'معرّف محطة القيام';

  @override
  String get adminTrainToStationId => 'معرّف محطة الوصول';

  @override
  String get adminTrainTypeLabel => 'نوع القطار';

  @override
  String get adminTrainClassLabel => 'الدرجة';

  @override
  String get adminTrainPriceOptional =>
      'السعر بالجنيه المصري - اختياري حتى التأكيد';

  @override
  String get adminTrainFirstClassPrice => 'سعر الدرجة الأولى';

  @override
  String get adminTrainSecondClassPrice => 'سعر الدرجة الثانية';

  @override
  String get adminTrainDepartureTime => 'ميعاد القيام (24 ساعة)';

  @override
  String get adminTrainArrivalTime => 'ميعاد الوصول (24 ساعة)';

  @override
  String get adminTrainDurationLabel => 'المدة (بالساعات والدقائق)';

  @override
  String get adminTrainSourceUrl => 'رابط المصدر الرسمي الآمن';

  @override
  String get adminTrainVerifiedTitle => 'تم التحقق من البيانات من المصدر';

  @override
  String get adminTrainVerifiedHelp =>
      'تظل الرحلة مسودة ومخفية للمستخدمين حتى توثيق جميع البيانات من رابط رسمي.';

  @override
  String get adminTrainStopsOrder => 'محطات التوقف بالترتيب';

  @override
  String get adminTrainAddStop => 'إضافة محطة توقف';

  @override
  String get adminTrainDeleteStop => 'حذف محطة التوقف';

  @override
  String adminTrainStopField(String number) {
    return 'محطة $number';
  }

  @override
  String get adminTrainStopsStatus => 'حالة توثيق التوقفات';

  @override
  String get adminTrainStopsVerified => 'موثقة رسمياً';

  @override
  String get adminTrainStopsPending => 'بانتظار التوثيق';

  @override
  String get adminTrainServiceStatus => 'حالة التشغيل';

  @override
  String get adminTrainInvalidRouteData => 'بيانات الرحلة غير صحيحة.';

  @override
  String adminTrainLengthLimit(String count) {
    return 'الحد الأقصى $count حرف';
  }

  @override
  String get adminTrainNumberValidation => 'اكتب رقم القطار أو اتركه كمسودة';

  @override
  String get adminTrainTimeValidation => 'اكتب الوقت بنظام ٢٤ ساعة، مثل ١٤:٣٠.';

  @override
  String get adminTrainPriceValidation => 'أدخل سعراً صحيحاً بالجنيه';

  @override
  String get adminTrainDurationValidation => 'اكتب المدة بالساعات والدقائق.';

  @override
  String get adminTrainSourceValidation => 'أدخل رابطاً رسمياً آمناً.';

  @override
  String get adminScheduleSectionTitle => 'مواعيد القطارات الثابتة';

  @override
  String get adminScheduleAdd => 'إضافة موعد قطار';

  @override
  String get adminScheduleVerificationNotice =>
      'لا تظهر عبارة «مواعيد ثابتة من جدول الهيئة» إلا للمواعيد الموثقة برابط رسمي من هيئة السكك الحديدية.';

  @override
  String get adminScheduleEmpty => 'لا توجد مواعيد قطارات موثقة حالياً.';

  @override
  String get adminScheduleDays => 'أيام التشغيل';

  @override
  String get adminScheduleNotVerified => 'غير موثق';

  @override
  String get adminScheduleDayRequired => 'اختر يوم تشغيل واحداً على الأقل.';

  @override
  String get adminScheduleWaitForStations =>
      'انتظر تحميل المحطات قبل تعديل المواعيد.';

  @override
  String get adminScheduleSaveError => 'تعذر حفظ الموعد.';

  @override
  String get adminScheduleDeleteError => 'تعذر حذف الموعد.';

  @override
  String get adminScheduleLoadError => 'تعذر تحميل مواعيد القطارات.';

  @override
  String get adminPendingCoordinatesInstructions =>
      'أدخل رابط خرائط كاملًا للموقع الدقيق لكل محطة.';

  @override
  String get adminPendingCoordinatesEmpty =>
      'لا توجد محطات معلّمة بإحداثيات ناقصة.';

  @override
  String adminPendingCoordinatesCount(String count) {
    return 'عدد المحطات: $count';
  }

  @override
  String get adminGoogleMapsLink => 'رابط خرائط جوجل';

  @override
  String get adminSaveCoordinates => 'حفظ الإحداثيات';

  @override
  String get adminCoordinatesUrlError =>
      'تعذر استخراج الإحداثيات من الرابط. استخدم رابط خرائط كاملًا.';

  @override
  String adminCoordinatesSaved(String name) {
    return 'تم حفظ إحداثيات $name';
  }

  @override
  String get adminCoordinatesSaveError => 'فشل حفظ الإحداثيات.';

  @override
  String get adminScheduleEdit => 'تعديل موعد قطار';

  @override
  String get adminSchedulePriceValidation => 'أدخل سعراً من 0 إلى 10000 ج.م';

  @override
  String get adminUrbanNetworksTitle => 'خطوط المترو ووسائل النقل الحديثة';

  @override
  String get adminUrbanNetworksLoadError => 'تعذر تحميل بيانات الشبكات.';

  @override
  String get adminUrbanNoLines => 'لا توجد خطوط لهذه الوسيلة.';

  @override
  String get adminUrbanDraftHidden => 'مسودة - مخفية';

  @override
  String get adminUrbanModeLabel => 'وسيلة النقل';

  @override
  String get adminUrbanSchedulesAndFares => 'المواعيد والأسعار';

  @override
  String get adminUrbanMetroPreview => 'معاينة المترو';

  @override
  String get adminUrbanStationAlreadyExists =>
      'المحطة موجودة بالفعل في هذا الخط.';

  @override
  String get adminUrbanStationsSaved => 'تم حفظ المحطات.';

  @override
  String get adminUrbanStationsSaveError =>
      'تعذر حفظ المحطات في قاعدة البيانات.';

  @override
  String get adminUrbanServiceSaved => 'تم حفظ المواعيد والأسعار.';

  @override
  String get adminUrbanServiceSaveError =>
      'تعذر حفظ المواعيد والأسعار في قاعدة البيانات.';

  @override
  String get adminUrbanMoveUp => 'تحريك لأعلى';

  @override
  String get adminUrbanMoveDown => 'تحريك لأسفل';

  @override
  String get adminUrbanMapHelp =>
      'اضغط على الخريطة لاختيار موقع المحطة وملء الإحداثيات.';

  @override
  String get adminUrbanStationNameTooLong => 'الحد الأقصى 120 حرفاً';

  @override
  String get adminUrbanFirstTrip => 'أول رحلة';

  @override
  String get adminUrbanLastTrip => 'آخر رحلة';

  @override
  String get adminUrbanPeakFrequency => 'التكرار وقت الذروة بالدقائق';

  @override
  String get adminUrbanOffPeakFrequency => 'التكرار خارج الذروة بالدقائق';

  @override
  String get adminUrbanFrequencyValidation => 'أدخل رقماً من 1 إلى 180';

  @override
  String adminUrbanStationBandOneOrMore(Object count) {
    return '$count محطة أو أكثر';
  }

  @override
  String adminUrbanStationBandRange(Object max, Object min) {
    return '$min-$max محطة';
  }

  @override
  String adminUrbanDeleteStationConfirm(Object name) {
    return 'هل تريد حذف \"$name\" من هذا الخط؟';
  }

  @override
  String get adminUrbanLatitudeOptional => 'خط العرض (اختياري)';

  @override
  String get adminUrbanLongitudeOptional => 'خط الطول (اختياري)';

  @override
  String get adminUrbanTimeFormat => 'مثال: ١٤:٣٠';

  @override
  String get adminDemoLoginLabel => 'الدخول التجريبي كمشرف - دون تسجيل';

  @override
  String get adminMetroPreviewLoadError => 'تعذر تحميل بيانات المصدر الموحد.';

  @override
  String get adminMetroPreviewTitle => 'معاينة بيانات المترو';

  @override
  String get adminPreviewOnly => 'معاينة فقط';

  @override
  String get adminMetroPreviewNotice =>
      'بيانات المترو هنا للمعاينة الإدارية فقط. المحطات غير موثقة ولا تُعرض للركاب. المواعيد والأسعار تقديرية وليست بيانات تشغيل مباشرة.';

  @override
  String adminMetroPositionCount(Object count) {
    return 'إجمالي مواضع المحطات: $count';
  }

  @override
  String adminMetroUniqueStationCount(Object count) {
    return 'المحطات الفعلية بعد احتساب التبادل مرة واحدة: $count';
  }

  @override
  String adminMetroLineStationCount(Object count, Object line) {
    return 'الخط $line: $count محطة';
  }

  @override
  String get adminMetroPlannerTitle => 'حساب أقصر مسار';

  @override
  String get adminMetroFromStation => 'من محطة';

  @override
  String get adminMetroToStation => 'إلى محطة';

  @override
  String get adminMetroFareCategory => 'فئة التذكرة';

  @override
  String get adminMetroFareStandard => 'عادية';

  @override
  String get adminMetroFareSeniorMilitaryPolice =>
      'كبار السن 60+ / الجيش / الشرطة';

  @override
  String get adminMetroFareAccessibility => 'ذوو الهمم';

  @override
  String adminMetroTransferAt(Object station) {
    return 'هتبدل في محطة $station';
  }

  @override
  String get adminMetroExamples => 'أمثلة التحقق';

  @override
  String get adminMetroOperatingHours => 'المواعيد المتوقعة';

  @override
  String get adminMetroFirstTripEstimate =>
      'موعد أول رحلة (تقديري): 05:15 صباحًا';

  @override
  String get adminMetroLastTripEstimate =>
      'موعد آخر رحلة (تقديري): 00:30 بعد منتصف الليل';

  @override
  String get adminMetroPeakFrequencyEstimate =>
      'التقاطر وقت الذروة (تقديري): 4-6 دقائق';

  @override
  String get adminMetroNightFrequencyEstimate =>
      'التقاطر بالليل (تقديري): 8-10 دقائق';

  @override
  String adminMetroJourneyDurationEstimate(Object line, Object minutes) {
    return 'مدة الرحلة الكاملة المتوقعة للخط $line: حوالي $minutes دقيقة (تقديري)';
  }

  @override
  String get adminMetroEstimatedFares => 'أسعار تقديرية للمعاينة';

  @override
  String adminMetroFareBandEstimate(
    Object discounted,
    Object max,
    Object min,
    Object standard,
  ) {
    return '$min-$max محطة: $standard جنيه، والمخفض $discounted جنيه (تقديري)';
  }

  @override
  String get adminMetroAccessibilityFareEstimate =>
      'ذوو الهمم: 5 جنيهات لأي عدد محطات (تقديري)';

  @override
  String get adminMetroMonthlyPassEstimate =>
      'الاشتراك الشهري - 60 رحلة (تقديري)';

  @override
  String adminMetroFareEstimate(Object price) {
    return '$price جنيه (تقديري)';
  }

  @override
  String adminMetroStationGovernorate(Object name) {
    return 'المحافظة: $name';
  }

  @override
  String adminMetroStationType(Object type) {
    return 'النوع: $type';
  }

  @override
  String adminMetroStationLine(Object line) {
    return 'الخط: $line';
  }

  @override
  String adminMetroStationTransfer(Object transfer) {
    return 'تبادل: $transfer';
  }

  @override
  String get adminMetroStationVerified => 'موثقة';

  @override
  String get adminMetroStationUnverifiedEstimate => 'غير موثقة - تقديري';

  @override
  String get adminMetroLineOneRoute => 'الخط الأول - حلوان - المرج الجديدة';

  @override
  String get adminMetroLineTwoRoute => 'الخط الثاني - شبرا الخيمة - المنيب';

  @override
  String get adminMetroLineThreeRoute =>
      'الخط الثالث - عدلي منصور - جامعة القاهرة / الكيت كات';

  @override
  String adminMetroLineTitle(Object count, Object route) {
    return '$route ($count محطة)';
  }

  @override
  String get adminMetroLineThreeBranches =>
      'فرع روض الفرج: الكيت كات، السودان، إمبابة، البوهي، القومية العربية، الطريق الدائري، روض الفرج.\nفرع جامعة القاهرة: الكيت كات، التوفيقية، وادي النيل، جامعة الدول، بولاق الدكرور، جامعة القاهرة.';

  @override
  String adminMetroJourneySummary(
    Object count,
    Object fare,
    Object from,
    Object to,
  ) {
    return 'من $from إلى $to = $count محطة = $fare';
  }

  @override
  String get adminMetroEstimatedLabel => 'تقديري';

  @override
  String adminMetroFareBandFare(Object price) {
    return '$price جنيه';
  }

  @override
  String get adminMetroYes => 'نعم';

  @override
  String get adminMetroNo => 'لا';

  @override
  String get adminDuplicateReportTitle => 'تقرير المحطات المكررة';

  @override
  String get adminDuplicateReportDescription =>
      'يقتصر الدمج التلقائي على محطات المصدر الموحد ذات الاسم المتطابق حرفياً والمسافة الأقل من 100 متر. يُخفى سجل الاسم البديل فقط ولا يُحذف أي سجل. وتبقى الحالات الأخرى للمراجعة اليدوية.';

  @override
  String get adminDuplicateSeedLoadError => 'تعذر تحميل قائمة المحطات الموحدة.';

  @override
  String get adminDuplicateCloudLoadError =>
      'تعذر تحميل المحطات من قاعدة البيانات.';

  @override
  String get adminDuplicateAllRecords => 'كل سجلات المحطات';

  @override
  String get adminDuplicateAutoCandidates => 'مرشحة للدمج التلقائي';

  @override
  String get adminDuplicateManualPairs => 'أزواج للمراجعة اليدوية';

  @override
  String get adminDuplicateBackToStations => 'العودة للمحطات';

  @override
  String get adminDuplicateMergeInProgress => 'جارٍ الدمج الآمن...';

  @override
  String get adminDuplicateMergeAll => 'تنفيذ الدمج الآمن جماعياً';

  @override
  String get adminDuplicateSuggestedMerges => 'الدمج التلقائي المقترح';

  @override
  String get adminDuplicateCanonicalExplanation =>
      'اختيار المحطة الأساسية يعتمد على دقة الإحداثيات المعلنة إن وُجدت، ثم أولوية المصدر، ثم نقطة خرائط الشوارع المفتوحة؛ وعند التعادل يُستخدم معرّف ثابت لضمان نتيجة قابلة للتكرار.';

  @override
  String get adminDuplicateNeedsReview => 'تحتاج مراجعة يدوية';

  @override
  String get adminDuplicateNoReviewPairs => 'لا توجد أزواج تحتاج مراجعة يدوية.';

  @override
  String adminDuplicateDistance(Object distance) {
    return '$distance م';
  }

  @override
  String adminDuplicateCanonicalId(Object id) {
    return 'الأساسية: $id';
  }

  @override
  String adminDuplicateAliasId(Object id) {
    return 'ستُخفى كاسم بديل: $id';
  }

  @override
  String adminDuplicateCanonicalCoordinates(Object lat, Object lng) {
    return 'الإحداثيات الأساسية: $lat, $lng';
  }

  @override
  String get adminDuplicateNameUnavailable => 'اسم غير متاح';

  @override
  String adminDuplicateGovernorate(Object name) {
    return 'المحافظة: $name';
  }

  @override
  String get adminDuplicateGovernorateUnknown => 'غير محددة';

  @override
  String adminDuplicateCoordinates(Object lat, Object lng) {
    return 'الإحداثيات: $lat, $lng';
  }

  @override
  String adminDuplicateId(Object id) {
    return 'المعرّف: $id';
  }

  @override
  String get adminDuplicateFromSource => 'من المصدر الموحد';

  @override
  String get adminDuplicateOtherRecord => 'سجل آخر';

  @override
  String get adminDuplicateOutsideSource => 'يوجد سجل خارج المصدر الموحد';

  @override
  String get adminDuplicateDistanceReview =>
      'المسافة من 100 إلى أقل من 500 متر';

  @override
  String get adminDuplicateNamesDiffer => 'الاسمان غير متطابقين حرفياً';

  @override
  String get adminDuplicateSpatialOverlap =>
      'تداخل مكاني لا يسمح بدمج المجموعة تلقائياً';

  @override
  String get adminDuplicateLastMergeResult => 'نتيجة آخر دمج جماعي';

  @override
  String adminDuplicateMergedCount(Object count) {
    return 'أزواج دُمجت وأُخفي اسمها البديل: $count';
  }

  @override
  String adminDuplicateRemainingCount(Object count) {
    return 'أزواج باقية للمراجعة اليدوية: $count';
  }

  @override
  String adminDuplicateFailedCount(Object count) {
    return 'عمليات لم تكتمل: $count';
  }

  @override
  String get adminDuplicateConfirmTitle => 'تأكيد الدمج الجماعي الآمن';

  @override
  String adminDuplicateConfirmMessage(Object mergeCount, Object reviewCount) {
    return 'سيتم إخفاء $mergeCount سجل اسم بديل فقط، مع حفظ رابطه بالمحطة الأساسية في سجل المراجعة. لن يُحذف أي مستند. وستبقى $reviewCount أزواج للمراجعة اليدوية.';
  }

  @override
  String get adminDuplicateGoBack => 'رجوع';

  @override
  String get adminDuplicateExecute => 'نفّذ الدمج';

  @override
  String get adminDuplicateAdminRequired =>
      'يلزم تسجيل الدخول كأدمن لتنفيذ الدمج.';

  @override
  String adminDuplicateMergeSuccess(Object count) {
    return 'تم إخفاء $count اسم بديل دون حذف أي سجل.';
  }

  @override
  String adminDuplicateMergePartial(Object count, Object failedCount) {
    return 'تم إخفاء $count اسم بديل؛ تعذرت $failedCount عملية، والتفاصيل في التقرير.';
  }

  @override
  String get adminDuplicateMergeError => 'فشل الدمج.';

  @override
  String adminReportedDelayRoute(Object from, Object to) {
    return 'تأخير مُبلغ عنه: $from → $to';
  }

  @override
  String get mapApproximateLocationPending => 'موقع تقريبي - جاري التأكد';

  @override
  String get notificationsChannelName => 'تنبيهات الرحلات';

  @override
  String get notificationsChannelDescription =>
      'تذكيرات المواعيد والتنبيهات المحلية للرحلات المفضلة';

  @override
  String get notificationsFavoriteTripTitle => 'تذكير برحلتك المفضلة';

  @override
  String notificationsFavoriteTripBody(Object destination, Object time) {
    return 'موعد مسجل إلى $destination الساعة $time. قد يختلف عن جدول اليوم.';
  }

  @override
  String get notificationsCrowdTitle => 'بلاغات ازدحام على خط مفضل';

  @override
  String notificationsCrowdBody(Object count, Object line) {
    return 'وردت $count بلاغات محلية عن ازدحام في $line.';
  }

  @override
  String get adminTrainEstimatedData => 'بيانات تقديرية';

  @override
  String adminTrainExtraStops(String count) {
    return '+ $count محطات';
  }

  @override
  String get adminTrainFirstClassFare => 'أولى';

  @override
  String get adminTrainSecondClassFare => 'ثانية';

  @override
  String get adminTrainCurrency => 'جنيه';

  @override
  String get adminOverviewLoadError => 'تعذر تحميل بيانات لوحة التحكم.';

  @override
  String get adminOverviewTitle => 'لوحة تحكم النقل في مصر';

  @override
  String get adminOverviewStations => 'إجمالي المحطات';

  @override
  String get adminOverviewTrainPairs => 'أزواج القطارات';

  @override
  String get adminOverviewVerifiedFares => 'الأسعار الموثقة';

  @override
  String get adminOverviewVerifiedCoordinates => 'الإحداثيات الموثقة';

  @override
  String get adminOverviewManualReview => 'المتبقي للمراجعة اليدوية';

  @override
  String get adminOverviewTransportModes => 'وسائل النقل المعتمدة';

  @override
  String adminOverviewModeCount(String count) {
    return '$count وسائل';
  }

  @override
  String get adminOverviewAddStation => 'إضافة محطة';

  @override
  String get adminOverviewAddFare => 'إضافة سعر';

  @override
  String get adminOverviewTotalTrips => 'إجمالي الرحلات';

  @override
  String get adminOverviewLoadingTrips => 'جارٍ تحميل إجمالي الرحلات...';

  @override
  String get adminOverviewTripsLoadError => 'تعذر تحميل إجمالي الرحلات.';

  @override
  String get adminOverviewLoadingReports => 'جارٍ تحميل البلاغات...';

  @override
  String get adminOverviewLoadingRatings => 'جارٍ تحميل التقييمات...';

  @override
  String get adminLiveEventsTitle => 'التحديثات المباشرة';

  @override
  String get adminLiveFeedUnavailable =>
      'تعذّر تحميل التحديثات المباشرة. تحقق من رمز الخادم والاتصال.';

  @override
  String get adminLiveUpdatesDisabled => 'التحديثات الحية غير مفعّلة حاليا.';

  @override
  String get adminLiveFeedEmpty => 'لا توجد تحديثات جديدة.';

  @override
  String get adminNewEventBadge => 'جديد';

  @override
  String get adminAiReportsTitle => 'بلاغات الرحلات والتأخير';

  @override
  String get adminAiReportDelay => 'تأخير مُبلغ عنه';

  @override
  String get adminAiReportArrival => 'وصول فعلي';

  @override
  String get adminAiReportNoNote => 'لا توجد ملاحظة';

  @override
  String get adminMinuteSingular => 'دقيقة';

  @override
  String get adminMinuteDual => 'دقيقتان';

  @override
  String get adminMinutePlural => 'دقائق';

  @override
  String get adminEventNewRating => 'تقييم جديد';

  @override
  String get adminEventNewTripReport => 'بلاغ رحلة جديد';

  @override
  String get adminEventNewCrowdReport => 'بلاغ ازدحام جديد';

  @override
  String get adminEventNewJourney => 'رحلة جديدة';

  @override
  String get adminEventNewUpdate => 'تحديث جديد';

  @override
  String get adminCouldNotLoadStations =>
      'تعذر تحميل المحطات، يرجى المحاولة لاحقًا';

  @override
  String get adminCouldNotLoadStationData =>
      'تعذر تحميل بيانات المحطات، يرجى المحاولة لاحقًا';

  @override
  String get adminCairoMetroThreeLines => 'مترو القاهرة - 3 خطوط';

  @override
  String adminStationCount(int count) {
    return '$count محطة';
  }

  @override
  String adminRealStationCount(int count) {
    return '$count محطة حقيقية';
  }

  @override
  String get adminLineOne => 'الخط الأول';

  @override
  String get adminLineTwo => 'الخط الثاني';

  @override
  String get adminLineThree => 'الخط الثالث';

  @override
  String get homeDelayCarbonEstimate => 'تقدير التأخير والأثر الكربوني';

  @override
  String get homeConsultVerifiedTrip => 'استعلم عن رحلة موثقة';

  @override
  String get homeCanCatchTrainYes => 'نعم، ستلحق بالقطار.';

  @override
  String get homeCanCatchTrainNo => 'لا، قد يفوتك القطار.';

  @override
  String homeNextTrainAlternative(String time) {
    return 'البديل: القطار التالي الساعة $time.';
  }

  @override
  String get homeAddDistanceToEstimate => 'أضف المسافة للتقدير';

  @override
  String get homeEstimateSource =>
      'المصدر: الجهات الحكومية البريطانية لعام ٢٠٢٤ والهيئة الحكومية الدولية المعنية بتغير المناخ';

  @override
  String get homeShowDetails => 'عرض التفاصيل';

  @override
  String get homeHideDetails => 'إخفاء التفاصيل';

  @override
  String get mapNeedInternet => 'الخريطة تحتاج إلى اتصال بالإنترنت.';

  @override
  String get mapMyLocation => 'موقعي';

  @override
  String mapLineLabel(String line) {
    return 'الخط: $line';
  }

  @override
  String get mapNearestTripSearching => 'جارٍ البحث عن أقرب رحلة مسجلة...';

  @override
  String get mapScheduleUnavailable => 'لا توجد مواعيد موثقة لعرضها الآن.';

  @override
  String get mapNoNearbyTrip => 'لا توجد رحلة مسجلة قريبة حاليًا.';

  @override
  String get mapStartHere => 'ابدأ من هنا';

  @override
  String get mapGoThere => 'اذهب إليها';

  @override
  String get mapOpenSearchFailure => 'تعذر فتح البحث لهذه المحطة حاليًا.';

  @override
  String get mapOpenExternalMapsFailure => 'تعذر فتح تطبيق الخرائط حاليًا.';

  @override
  String get mapPartialRouteUnavailable =>
      'جزء من المسار غير متوفر في بيانات المحطات الحالية.';

  @override
  String mapNearestTripInfo(String time, String destination) {
    return 'أقرب رحلة مسجلة: $time إلى $destination';
  }

  @override
  String get mapTimeUnspecified => '—';

  @override
  String get historicalScheduleNotice =>
      'هذه المواعيد من جداول تاريخية وقد تختلف عن جدول اليوم.';

  @override
  String get aiChatStartRequired => 'يرجى اختيار نقطة الانطلاق والوجهة.';

  @override
  String get aiChatTitle => 'مساعد الرحلات';

  @override
  String get aiChatFromHint => 'مدينة البداية';

  @override
  String get aiChatToHint => 'مدينة الوجهة';

  @override
  String get aiChatRouteButton => 'اعرض مسار الرحلة';

  @override
  String get aiChatQuestionHint => 'اكتب سؤالك عن الرحلة';

  @override
  String get aiChatSendQuestion => 'إرسال السؤال';

  @override
  String aiChatStationsCount(int count) {
    return 'المحطات: $count';
  }

  @override
  String aiChatDurationLabel(int minutes) {
    return 'المدة: $minutes دقيقة';
  }

  @override
  String aiChatTransfersLabel(int count) {
    return 'التبديل: $count';
  }

  @override
  String aiChatLineLabel(String line) {
    return 'الخط $line';
  }

  @override
  String aiChatRouteLeg(String from, String to) {
    return 'من $from إلى $to';
  }

  @override
  String aiChatStationsOnLeg(int count) {
    return '$count محطة';
  }

  @override
  String get notificationsSettingsTitle => 'تنبيهات الرحلات';

  @override
  String get notificationsEnabled => 'تشغيل التنبيهات';

  @override
  String get notificationsEnabledSubtitle =>
      'تذكيرات محلية يومية حسب موعد القيام المحفوظ، وتعمل عند إغلاق التطبيق.';

  @override
  String get notificationReminderBeforeTrip => 'التذكير قبل موعد الرحلة';

  @override
  String notificationReminderMinutes(int minutes) {
    return '$minutes دقائق';
  }

  @override
  String get notificationSettingsUpdateFailed =>
      'تعذر تحديث إعدادات التنبيهات حاليًا.';

  @override
  String get notificationReminderSaveFailed => 'تعذر حفظ وقت التذكير حاليًا.';

  @override
  String get notificationScheduleDisclaimer =>
      'المواعيد المحفوظة تاريخية وقد تختلف عن جدول اليوم. لا يصدر تنبيه الزحام إلا عند تكرار بلاغات محلية عن خط مفضل. لا يتوفر حاليًا مصدر موثوق للتأخير أو تغييرات الخط أو الضغط الحي، لذلك لا نرسل تنبيهات تخمينية. على هواتف شاومي قد يلزم تفعيل التشغيل التلقائي واستثناء التطبيق من توفير البطارية.';

  @override
  String get meetingPointShareAction => 'مشاركة الموقع';

  @override
  String get meetingPointLinkCopied => 'تم نسخ رابط نقطة التقابل.';

  @override
  String get searchNearestMetroFailure => 'تعذر تحميل أقرب محطة مترو حاليًا.';

  @override
  String get searchSharedTransportChooseTwo =>
      'مفيش وسيلة مباشرة بين المحطتين دول، جرب محطتين من نفس الوسيلة.';

  @override
  String get searchMetroStationCodesFailure =>
      'تعذر تجهيز بيانات محطات الرحلة حاليًا.';

  @override
  String get settingsNotificationsTitle => 'تنبيهات الرحلات';

  @override
  String get settingsNotificationsSubtitle => 'إدارة تذكيرات الرحلات المفضلة';

  @override
  String get settingsAiAssistantTitle => 'مساعد الرحلات الذكي';

  @override
  String get settingsMeetingPointTitle => 'نقطة التقابل';

  @override
  String get settingsGreenImpactTitle => 'أثري الأخضر';

  @override
  String get tripFavoriteAdd => 'أضف للمفضلة';

  @override
  String get tripFavoriteRemove => 'إزالة من المفضلة';

  @override
  String tripDepartureTime(String time) {
    return 'وقت القيام: $time';
  }

  @override
  String get tripShowOnMap => 'عرض على الخريطة';

  @override
  String get resultsSchedulesAdmin => 'ستُضاف المواعيد من الإدارة.';

  @override
  String get resultsOsmStations => 'محطات خرائط الشوارع المفتوحة';

  @override
  String get approximateTrainRoute => 'رحلة قطار تقريبية';

  @override
  String get approximateDirectTrainRoute => 'رحلة مباشرة تقريبية';

  @override
  String get approximateOneTransferTrainRoute => 'رحلة بتحويلة واحدة تقريبية';

  @override
  String get noDirectTrainRoute => 'لا توجد رحلة مباشرة';

  @override
  String approximateFromStation(String station) {
    return 'من: $station';
  }

  @override
  String approximateToStation(String station) {
    return 'إلى: $station';
  }

  @override
  String get approximateScheduleWarning => 'مواعيد تقريبية - تحقق من المحطة.';

  @override
  String get approximateDurationUnavailable =>
      'أضف إحداثيات المحطات لحساب المدة.';

  @override
  String approximateDurationLabel(String duration) {
    return 'المدة التقديرية: $duration';
  }

  @override
  String approximateTransferAt(String station) {
    return 'التحويلة في $station';
  }

  @override
  String approximateLegLabel(int index, String from, String to) {
    return 'الجزء $index: $from إلى $to';
  }

  @override
  String get homeOperationalPressureUnavailable =>
      'لا يتوفر التوقع حتى تتوفر مواعيد موثقة وتقارير فعلية حديثة.';

  @override
  String get homeDelayScenarioTitle => 'ماذا لو تأخر القطار 15 دقيقة؟';

  @override
  String homeDelayLeaveAt(int minutes, String time) {
    return 'إذا تأخر القطار $minutes دقيقة، اخرج من المنزل الساعة $time.';
  }

  @override
  String get homeCarbonEstimateTitle => 'تقدير الكربون';

  @override
  String get homeCarbonEstimateDescription =>
      'تقدير مبني على عوامل الانبعاثات الحكومية البريطانية';

  @override
  String get homeOsmCoverageTitle =>
      'توجد أقل من ٥ محطات على خرائط الشوارع المفتوحة في ٧٫٤٪ من المحافظات';

  @override
  String get homeOsmCoverageDescription =>
      'لذلك نستخدم بلاغات الركاب والبيانات المحلية، لا الخرائط وحدها.';

  @override
  String get resultsNoStations => 'لا توجد محطات متاحة.';

  @override
  String get aiChatServerResponseUnreadable =>
      'تعذر فهم رد الخادم. حاول مرة أخرى.';

  @override
  String get aiChatShowRouteOnMap => 'عرض المسار على الخريطة';

  @override
  String get exploreStations => 'استكشف المحطات';

  @override
  String get notificationPermissionNotice =>
      'اسمح بإشعارات التطبيق والتنبيهات الدقيقة لتفعيل التذكيرات.';

  @override
  String get adminAiDashboardDisclosure =>
      'يعتمد هذا على متوسط بلاغات التأخير الفعلية التي يرسلها المستخدمون خلال آخر 7 أيام. لا يعرض توقعًا قبل توفر جدول موثق وبلاغات حديثة للمسار.';

  @override
  String get adminPricesTitle => 'أسعار التذاكر';

  @override
  String get adminTransportSettingsTitle => 'تحديث الأسعار والمواعيد';

  @override
  String get adminTransportSettingsDescription =>
      'تُحفظ إعدادات كل وسيلة وتُحدّث محطاتها المرتبطة.';

  @override
  String adminTransportSettingsSaved(String count) {
    return 'تم تحديث الإعدادات لـ $count محطة';
  }

  @override
  String transportLastUpdated(String date) {
    return 'آخر تحديث: $date';
  }

  @override
  String transportPricesUpdated(String date) {
    return 'الأسعار محدثة بتاريخ $date';
  }

  @override
  String transportModePriceLabel(String mode, String price) {
    return '$mode: $price جنيه';
  }

  @override
  String get transportPricesUnavailable => 'تعذر تحميل الأسعار الحالية.';

  @override
  String get adminAddPrice => 'إضافة سعر جديد';

  @override
  String get adminEditPrice => 'تعديل السعر';

  @override
  String get adminFrom => 'من';

  @override
  String get adminTo => 'إلى';

  @override
  String get adminTransportMode => 'وسيلة النقل';

  @override
  String get adminGrade => 'الدرجة / النوع';

  @override
  String get adminPrice => 'السعر';

  @override
  String get adminFareDate => 'تاريخ سريان السعر';

  @override
  String get adminPriceSource => 'مصدر السعر الرسمي (الرابط)';

  @override
  String get adminConfirmCurrentOfficialPrice =>
      'أؤكد أن السعر من مصدر رسمي وساري حاليًا';

  @override
  String get adminNoPrices => 'لا توجد أسعار مسجلة.';

  @override
  String get adminDeletePrice => 'حذف السعر';

  @override
  String get adminDeletePriceConfirm => 'هل تريد حذف هذا السعر؟';

  @override
  String get adminArabicName => 'الاسم بالعربية';

  @override
  String get adminEnglishName => 'الاسم بالإنجليزية';

  @override
  String get adminCity => 'المدينة';

  @override
  String get adminSelectGovernorate => 'اختر المحافظة';

  @override
  String get adminTransportTypes => 'وسائل النقل';

  @override
  String get adminSelectTransportType => 'اختر وسيلة نقل واحدة على الأقل';

  @override
  String get adminHideStation => 'إخفاء المحطة';

  @override
  String get adminHideStationConfirm =>
      'سيتم إخفاء المحطة عن الركاب. هل تريد المتابعة؟';

  @override
  String get adminRequiredField => 'هذا الحقل مطلوب';

  @override
  String get adminFareInvalid =>
      'تحقق من السعر والتاريخ والرابط الرسمي وتأكيد سريانه.';

  @override
  String get adminFareSameGovernorate => 'اختر محافظتين مختلفتين.';

  @override
  String get adminPriceUpdatedLive => 'تم التحديث مباشرة';

  @override
  String get adminFaresLabel => 'الأسعار';

  @override
  String get adminSchedulesLabel => 'المواعيد';

  @override
  String get adminMinStations => 'أقل عدد محطات';

  @override
  String get adminMaxStations => 'أقصى عدد محطات';

  @override
  String get adminSource => 'المصدر';

  @override
  String get adminFirstTrip => 'أول رحلة';

  @override
  String get adminLastTrip => 'آخر رحلة';

  @override
  String get adminPeakFrequency => 'التكرار وقت الذروة (دقيقة)';

  @override
  String get adminOffpeakFrequency => 'التكرار خارج الذروة (دقيقة)';

  @override
  String get adminNotes => 'ملاحظات';

  @override
  String get adminLineLabel => 'الخط';

  @override
  String get adminTransferStation => 'محطة تحويل';

  @override
  String get adminStationArabicName => 'اسم المحطة بالعربية';

  @override
  String get adminStationEnglishName => 'اسم المحطة بالإنجليزية';

  @override
  String get adminNoSchedules => 'لا توجد مواعيد مسجلة.';

  @override
  String get adminAddSchedule => 'إضافة موعد';

  @override
  String get adminEditSchedule => 'تعديل الموعد';

  @override
  String get adminDeleteSchedule => 'حذف الموعد';

  @override
  String get adminDeleteScheduleConfirm => 'هل تريد حذف هذا الموعد؟';

  @override
  String get adminBackendTokenRequired =>
      'سجّل الدخول برمز مسؤول الخادم لتعديل هذه البيانات.';

  @override
  String get modeMonorail => 'مونوريل';

  @override
  String get modeElectricTrain => 'قطار كهربائي';

  @override
  String get modeBrt => 'الترددي';

  @override
  String get offlinePlanTrainJourney => 'خطط رحلة بالقطار';

  @override
  String get offlineBundledDataDescription =>
      'يستخدم البحث بيانات الرحلات المحفوظة داخل التطبيق دون اتصال.';

  @override
  String get offlineTotalLabel => 'الإجمالي';

  @override
  String offlineLegLabel(int index) {
    return 'الرحلة $index · القطار';
  }

  @override
  String get offlineVerifiedStationLocations => 'مواقع المحطات الموثقة';

  @override
  String offlineCoordinatePlotSummary(int count) {
    return 'خريطة إحداثيات دون اتصال · $count موقع موثق';
  }

  @override
  String offlineVerifiedCoordinatesCount(int count) {
    return 'محطات بإحداثيات موثقة ($count)';
  }

  @override
  String offlineMissingCoordinatesCount(int count) {
    return 'مواقع تحتاج إلى إضافة يدوية ($count)';
  }

  @override
  String get offlineLocationPending => 'ستتم إضافة الموقع يدويًا';

  @override
  String get offlineDemoTitle => 'تجربة المنيا–الإسكندرية';

  @override
  String get offlineDemoButton => 'تجربة: المنيا ← الإسكندرية';

  @override
  String offlineDemoLoadError(String error) {
    return 'تعذر تحميل التجربة: $error';
  }

  @override
  String get offlineDemoTotalRoute =>
      'الإجمالي = المنيا–القاهرة + القاهرة–الإسكندرية';

  @override
  String offlineLoadError(String message) {
    return 'تعذر تحميل بيانات النقل المحفوظة دون اتصال: $message';
  }
}
