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
  String get transportMicrobus => 'ميكروباص';

  @override
  String get transportBus => 'أتوبيس';

  @override
  String transportCompareFare(String amount, String currency) {
    return 'السعر الموثق: $amount $currency';
  }

  @override
  String get transportCompareNoFare => 'السعر غير متاح';

  @override
  String transportCompareDeparture(String time) {
    return 'موعد المغادرة: $time';
  }

  @override
  String get transportCompareNoSchedule => 'مواعيد موثقة غير متاحة حالياً';

  @override
  String transportCompareRecommendation(String mode, String reason) {
    return '[AI] الترشيح: $mode — $reason';
  }

  @override
  String get transportCompareReason => 'أقل سعر موثق مع موعد مؤكد';

  @override
  String get stationBusName => 'محطة أتوبيس';

  @override
  String get stationTramName => 'محطة ترام';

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
  String get homeLineSharaElKheimaToElAteeb => 'شرا الخيمة - العطيب';

  @override
  String get homeLineDahlauToNewMarket => 'دحلاو - السوق الجديد';

  @override
  String homeLineStationCount(String count) {
    return '$count محطة';
  }

  @override
  String get homeStationMaghagheh => 'مغاغة';

  @override
  String get homeStationIshninHalt => 'محطة إشنين';

  @override
  String get homeStationAbaAlWaqf => 'محطة أبا الوقف';

  @override
  String get homeStationAlFant => 'الفنت';

  @override
  String get homeStationBeniMazar => 'بني مزار';

  @override
  String get meetingPointPrompt => 'اختر نقطة التقابل';

  @override
  String get homeStationMinya => 'المنيا';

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
  String get mapFilterMetro => 'مترو';

  @override
  String get mapFilterTrain => 'قطار';

  @override
  String get mapFilterMonorail => 'مونوريل';

  @override
  String get mapFilterElectricTrain => 'قطار كهربائي خفيف';

  @override
  String get mapFilterBrt => 'BRT الترددي';

  @override
  String get greaterCairo => 'القاهرة الكبرى';

  @override
  String get comingSoon => 'قريبًا';

  @override
  String get demoDataBadge => 'بيانات تجريبية';

  @override
  String mapPartialStationsNotice(int count) {
    return '$count محطات متاحة - باقي المحطات قريبًا.';
  }

  @override
  String get mapFilterTram => 'ترام';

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
  String get appName => 'TransitSync';

  @override
  String get loading => 'جارٍ التحميل…';

  @override
  String get errorTitle => 'حدث خطأ ما';

  @override
  String get errorBody => 'تأكد من اتصالك بالإنترنت ثم حاول مرة أخرى.';

  @override
  String get tripsServerUnavailable =>
      'خدمة الرحلات لا تستجيب الآن. حاول مرة أخرى.';

  @override
  String get tripsApiError => 'أعاد خادم الرحلات خطأ. حاول مرة أخرى.';

  @override
  String get retry => 'حاول مرة أخرى';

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
      'الحفظ التلقائي للخريطة غير متاح على هذا النظام.';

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
      'التنزيل غير متاح. اضبط مزود مربعات خرائط يسمح بالتخزين والتنزيل؛ لا يجوز تنزيل مربعات OSM العامة بالجملة.';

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
      'تسجيل دخول المسؤول غير متاح حاليًا لعدم اتصال خدمة المصادقة.';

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
  String get demoDataNote =>
      'لا يتضمن هذا المسار مواعيد أو بيانات ازدحام مباشرة موثقة.';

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
  String get mapStartTrip => 'ابدأ الرحلة';

  @override
  String get mapMeetingPointButton => 'تقابل نقطتين';

  @override
  String get mapOfflineNotice => 'وضع بدون إنترنت - المحطات متاحة.';

  @override
  String get mapOfflineRoadNotice =>
      'وضع بدون إنترنت - المحطات متاحة، وقد لا تتوفر خريطة الشوارع.';

  @override
  String get mapReload => 'إعادة تحميل الخريطة';

  @override
  String get mapUnavailable => 'الخريطة غير متاحة على هذا الجهاز.';

  @override
  String get mapLoadFailure =>
      'تعذّر تحميل الخريطة. تحقق من الاتصال ثم أعد المحاولة.';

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
  String get nearbyDistanceUnavailable =>
      'المسافة غير متاحة حتى يتم تفعيل الموقع.';

  @override
  String preferencesLoadError(String error) {
    return 'تعذّر تحميل الإعدادات: $error';
  }

  @override
  String get mapOsmAttribution =>
      'خرائط مجتمعية من OpenStreetMap · © مساهمو OpenStreetMap وليست رسمية';

  @override
  String get mapSourceOfficial => 'مصدر رسمي';

  @override
  String get mapSourceOpenData => 'بيانات مفتوحة';

  @override
  String get mapSourceOsm => 'OpenStreetMap · مجتمعي';

  @override
  String get mapSourceGoogleMaps => 'خرائط Google';

  @override
  String get noSchedulesAvailable =>
      'لا تتوفر جداول مواعيد موثوقة بعد؛ لذلك لا يمكن عرض نتائج رحلات.';

  @override
  String get modeTram => 'الترام';

  @override
  String get modeFerry => 'العبّارة';

  @override
  String get onboardingTitle => 'إعداد TransitSync';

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
      'الموقع غير متاح أو تم رفض الإذن. يمكنك اختيار محطة يدويًا.';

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
  String get settingsWalking => 'تفضيلات المشي';

  @override
  String get resetOnboarding => 'إعادة التجهيز';

  @override
  String get debugResetOnboardingShowLogs => 'إعادة التهيئة + عرض السجلات';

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
  String get simulationBadge => 'محاكاة · بيانات اصطناعية';

  @override
  String get savedItemsTitle => 'المحفوظات';

  @override
  String get savedItemUnavailable => 'غير متاح في بياناتنا الحالية';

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
      'بيانات منطقة المحطة غير متاحة؛ اختر محطة البداية يدويًا.';

  @override
  String get mapTilesUnavailable =>
      'الخريطة غير متاحة دون اتصال، لكن المحطات والخطوط ما زالت ظاهرة.';

  @override
  String get aiModelComparisonTitle => 'مقارنة WAPE بين النماذج';

  @override
  String get aiDashboardTitle => 'تحليلات الذكاء الاصطناعي';

  @override
  String get aiArrivalReportButton => 'القطر وصل فعلاً';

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
  String get aiSyntheticNotice =>
      'نتائج الذكاء الاصطناعي من بيانات اصطناعية وليست أعداد ركاب حقيقية.';

  @override
  String aiBestModel(String model) {
    return 'أقل WAPE لهذه الفترة: $model';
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
    return 'WAPE: $value';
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
  String get aiForecastSyntheticBadge => 'بيانات اصطناعية';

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
  String get aiPeakHoursTitle => 'ساعات الذروة الاصطناعية حسب الخط';

  @override
  String get aiRouteRankingTitle => 'إجمالي الركاب الاصطناعي حسب الخط';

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
  String get comparisonTitle => 'التقليدي مقابل TransitSync';

  @override
  String get comparisonUnavailable =>
      'لم تُقدَّم نتائج مقارنة للمحاكاة؛ لذلك لا يمكن عرض نسب تحسن.';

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
  String get aiSourceNote =>
      'ملفات نتائج الذكاء الاصطناعي تصرّح بأن مصدر بياناتها اصطناعي، ولا تتضمن مشاهدات ركاب حقيقية.';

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
  String get routeCodeHint => 'الصق رمز طريق TransitSync.';

  @override
  String get invalidRouteCode => 'رمز الطريق غير صالح أو غير مدعوم.';

  @override
  String get routeImported => 'تم استيراد الطريق وحفظه للاستخدام دون اتصال.';

  @override
  String get routeAlreadySaved => 'هذا الطريق محفوظ بالفعل.';

  @override
  String get pasteRouteCode => 'لصق من الحافظة';

  @override
  String get pitchTitle => 'TransitSync في لمحة';

  @override
  String get pitchProblemTitle => 'المشكلة';

  @override
  String get pitchProblemBody =>
      'بيانات النقل متفرقة، ولا يتضمن الملف الحالي جداول رحلات مكتملة.';

  @override
  String get pitchSolutionTitle => 'الحل';

  @override
  String get pitchSolutionBody =>
      'بيانات موثقة المصدر، واكتشاف أقرب محطة، واستخدام دون اتصال، مع فصل واضح بين بيانات النقل ونتائج الذكاء الاصطناعي المحاكاة.';

  @override
  String get pitchImpactTitle => 'ما الذي أظهرته التجربة؟';

  @override
  String get pitchImpactBody =>
      'هذه مقارنة نماذج على بيانات اصطناعية فقط، وليست قياساً لنتائج ركاب حقيقيين.';

  @override
  String pitchBaseline(String model, String wape) {
    return 'أقوى خط أساس: $model · WAPE $wape٪';
  }

  @override
  String pitchBestModel(String model, String wape) {
    return 'أفضل نموذج مُقيّم: $model · WAPE $wape٪';
  }

  @override
  String pitchRelativeImprovement(String percent) {
    return 'انخفاض WAPE مقارنة بأقوى خط أساس: $percent٪';
  }

  @override
  String get pitchNoComparison =>
      'لا تتوفر صفوف اختبار قابلة للمقارنة في ملفات النتائج.';

  @override
  String get pitchSyntheticFootnote =>
      'جميع أرقام الذكاء الاصطناعي هنا من بيانات محاكاة اصطناعية.';

  @override
  String get pitchViewAi => 'عرض تحليلات الذكاء الاصطناعي';

  @override
  String get navPitch => 'العرض التقديمي';

  @override
  String get sourceUnknown => 'المصدر غير متاح';

  @override
  String get navMore => 'المزيد';

  @override
  String get carbonTitle => 'أثري الأخضر';

  @override
  String get carbonStraightLineEstimate => 'تقريبي (خط مستقيم)';

  @override
  String get carbonEstimateDisclaimer =>
      'التوفير تقديري: المسافة بين المحطات × 0.12 كيلو CO2 لكل كم.';

  @override
  String get carbonUnavailable =>
      'تعذر حساب المسافة من بيانات المحطات المتاحة.';

  @override
  String carbonSavings(String amount) {
    return 'وفرت $amount كيلو CO2';
  }

  @override
  String carbonAdded(String amount) {
    return 'انبعاثات إضافية تقديريًا مقارنة بسيارة خاصة: $amount كجم مكافئ CO2';
  }

  @override
  String carbonTreeEquivalent(String count) {
    return 'ما يعادل امتصاص $count سنة-شجرة حضرية من CO2 تقريبًا';
  }

  @override
  String get carbonRecordTitle => 'تسجيل رحلة مكتملة؟';

  @override
  String get carbonRecordConfirmation =>
      'هل تريد تسجيل هذا التقدير في «أثري الأخضر» على هذا الجهاز فقط؟ أكّد فقط إذا كنت قد أتممت الرحلة.';

  @override
  String get carbonRecordTrip => 'أتممت هذه الرحلة';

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
      'سيتم عرض طريقة الحساب بعد إدخال معاملات انبعاثات موثقة ومصدر موثق لمسافة الرحلة.';

  @override
  String get carbonFactorsSource =>
      'لا توجد معاملات انبعاثات محلية موثقة مضافة حاليًا.';

  @override
  String get carbonImpactTitle => 'أثري الأخضر';

  @override
  String get myImpactTitle => 'تأثيري';

  @override
  String get communityImpactTitle => 'تأثيرنا';

  @override
  String get myImpactCo2Saved => 'انبعاثات CO2 التي وفرتها';

  @override
  String myImpactCo2Amount(String amount) {
    return '$amount كجم CO2';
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
    return 'وفرت $amount كيلو CO2 مع TransitSync';
  }

  @override
  String get carbonShareAction => 'شارك تأثيرك';

  @override
  String myImpactShareText(String savedEgp, String tripCount, String co2Saved) {
    return 'وفرت $savedEgp جنيهًا، وقمت بـ$tripCount رحلة، ووفرت $co2Saved كجم CO2 مع TransitSync';
  }

  @override
  String carbonTotal(String amount) {
    return 'صافي الأثر التقديري المسجل: $amount كجم مكافئ CO2';
  }

  @override
  String get carbonImpactEmpty => 'لا توجد رحلات مسجلة حتى الآن.';

  @override
  String get cityCarbonTitle => 'الأثر الأخضر للمدينة';

  @override
  String get backendPendingNotice =>
      'الميزة دي لسه متعملتش من ناحية الخادم، وفريق الباك إند هيعملها قريباً.';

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
      'تعذر فتح OpenStreetMap. حاول مرة أخرى لاحقاً.';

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
  String get meetingPointWalkOnly =>
      'أزمنة النقل غير متاحة من بيانات الرحلات؛ المعروض وقت مشي تقريبي فقط.';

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
      'تقييم السائق والإضاءة الحية غير متاحين دون بيانات موثوقة من الخادم.';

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
  String get feedbackIntro =>
      'تُحفظ الملاحظة على هذا الجهاز أولًا، ولا تُرسل إلى الخادم حاليًا.';

  @override
  String get feedbackChooseTrip => 'اختيار رحلة من السجل';

  @override
  String get feedbackNoRecentTrips => 'لا توجد رحلات حديثة لتقييمها.';

  @override
  String get feedbackTripUnavailable => 'بيانات المحطة لهذه الرحلة غير متاحة.';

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
  String get feedbackLineUnknown => 'غير محدد';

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
  String get feedbackSubmitted => 'تم إرسال التقييم بنجاح.';

  @override
  String get adminRatingsTitle => 'تقييمات الرحلات';

  @override
  String get adminRatingsEmpty => 'لا توجد تقييمات مرسلة بعد.';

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
      'الموقع غير متاح. يلزم إذن الموقع وتفعيل الخدمة قبل إعادة المحاولة.';

  @override
  String get safeTripArrivalMessage => 'وصلت بالسلامة ✅';

  @override
  String get safeTripLateMessage => 'لسه في الطريق، وكل شيء بخير.';
}
