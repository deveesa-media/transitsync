import 'package:flutter/widgets.dart';

import '../core/utils/context_extensions.dart';
import '../data/real_stations.dart';

class AdminStrings {
  const AdminStrings._(this.l10n, this.languageCode);

  factory AdminStrings.of(BuildContext context) =>
      AdminStrings._(context.l10n, context.langCode);

  final AppLocalizations l10n;
  final String languageCode;
  bool get isArabic => languageCode == 'ar';

  String get title => l10n.adminTitle;
  String get overview => l10n.navOverview;
  String get stations => l10n.adminStationsLabel;
  String get users => l10n.adminUsersLabel;
  String get settings => l10n.settings;
  String get adminSettings => l10n.adminSettingsTitle;
  String get signOut => l10n.signOut;
  String get cairoMetroStations => l10n.adminCairoMetroStations;
  String get addRealStation => l10n.adminAddRealStation;
  String get editStation => l10n.adminEditStation;
  String get deleteStation => l10n.adminDeleteStationTitle;
  String get cancel => l10n.cancel;
  String get delete => l10n.trustedContactsDelete;
  String get save => l10n.trustedContactsSave;
  String get realStationName => l10n.adminRealStationName;
  String get enterStationName => l10n.adminEnterStationName;
  String get metroLine => l10n.adminMetroLine;
  String get noStations => l10n.adminNoStations;
  String get realStationsLabel => l10n.adminRealStationsLabel;
  String get metroLinesLabel => l10n.adminMetroLinesLabel;
  String get linesSection => l10n.navLines;
  String get noUsers => l10n.adminNoUsers;
  String get email => l10n.email;
  String get password => l10n.password;
  String get serverAdminToken => l10n.adminServerAdminToken;
  String get serverAdminTokenHelp => l10n.adminServerAdminTokenHelp;
  String get signIn => l10n.signIn;
  String get invalidCredentials => l10n.adminInvalidCredentials;
  String get firebaseInitializing => l10n.adminFirebaseInitializing;
  String get firebaseInitializationFailed =>
      l10n.adminFirebaseInitializationFailed;
  String get adminServerUnavailable => l10n.adminServerUnavailable;
  String get liveEventsTitle => l10n.adminLiveEventsTitle;
  String get liveFeedUnavailable => l10n.adminLiveFeedUnavailable;
  String get liveFeedEmpty => l10n.adminLiveFeedEmpty;
  String get newEventBadge => l10n.adminNewEventBadge;
  String get aiReportsTitle => l10n.adminAiReportsTitle;
  String get aiReportDelay => l10n.adminAiReportDelay;
  String get aiReportArrival => l10n.adminAiReportArrival;
  String get aiReportNoNote => l10n.adminAiReportNoNote;
  String get trainRoutes => l10n.adminTrainRoutesTitle;

  String minutesLabel(int count) {
    if (count == 1) return l10n.adminMinuteSingular;
    if (count == 2 && isArabic) return l10n.adminMinuteDual;
    return l10n.adminMinutePlural;
  }

  String eventTitle(String eventType, String resource) =>
      switch ('$eventType:$resource') {
        'rating.created:rating' => l10n.adminEventNewRating,
        'report.created:ai_report' => l10n.adminEventNewTripReport,
        'report.created:station_crowd_report' => l10n.adminEventNewCrowdReport,
        'journey.created:carbon_record' => l10n.adminEventNewJourney,
        _ => l10n.adminEventNewUpdate,
      };

  String get couldNotLoadStations => l10n.adminCouldNotLoadStations;
  String get couldNotLoadStationData => l10n.adminCouldNotLoadStationData;
  String get cairoMetroThreeLines => l10n.adminCairoMetroThreeLines;
  String stationCount(int count) => l10n.adminStationCount(count);
  String realStationCount(int count) => l10n.adminRealStationCount(count);

  String cityName(String city) => switch (city) {
    'Minya' => l10n.adminCityMinya,
    'Cairo' => l10n.adminCityCairo,
    'Giza' => l10n.adminCityGiza,
    'Alexandria' => l10n.adminCityAlexandria,
    'Assiut' => l10n.adminCityAssiut,
    'Sohag' => l10n.adminCitySohag,
    'Qena' => l10n.adminCityQena,
    'Luxor' => l10n.adminCityLuxor,
    'Aswan' => l10n.adminCityAswan,
    'Beni Suef' => l10n.adminCityBeniSuef,
    'Faiyum' => l10n.adminCityFaiyum,
    'القاهرة' => l10n.governorateCairo,
    'الجيزة' => l10n.governorateGiza,
    'القليوبية' => l10n.governorateQalyubia,
    'Alexandria' || 'الإسكندرية' => l10n.governorateAlexandria,
    'البحيرة' => l10n.governorateBeheira,
    'مطروح' => l10n.governorateMatrouh,
    'الدقهلية' => l10n.governorateDakahlia,
    'الشرقية' => l10n.governorateSharqia,
    'الغربية' => l10n.governorateGharbia,
    'المنوفية' => l10n.governorateMonufia,
    'كفر الشيخ' => l10n.governorateKafrElSheikh,
    'دمياط' => l10n.governorateDamietta,
    'بورسعيد' => l10n.governoratePortSaid,
    'الإسماعيلية' => l10n.governorateIsmailia,
    'السويس' => l10n.governorateSuez,
    'شمال سيناء' => l10n.governorateNorthSinai,
    'جنوب سيناء' => l10n.governorateSouthSinai,
    'البحر الأحمر' => l10n.governorateRedSea,
    'الفيوم' => l10n.governorateFayoum,
    'بني سويف' => l10n.governorateBeniSuef,
    'المنيا' => l10n.governorateMinya,
    'أسيوط' => l10n.governorateAssiut,
    'سوهاج' => l10n.governorateSohag,
    'قنا' => l10n.governorateQena,
    'الأقصر' => l10n.governorateLuxor,
    'أسوان' => l10n.governorateAswan,
    'الوادي الجديد' => l10n.governorateNewValley,
    _ => '',
  };

  String regionName(String region) => switch (region) {
    'إقليم القاهرة الكبرى' => l10n.adminRegionGreaterCairo,
    'إقليم الإسكندرية' => l10n.adminRegionAlexandria,
    'إقليم الدلتا' => l10n.adminRegionDelta,
    'إقليم القناة وسيناء' => l10n.adminRegionCanalSinai,
    'إقليم شمال الصعيد' => l10n.adminRegionNorthUpperEgypt,
    'إقليم جنوب الصعيد والبحر الأحمر' => l10n.adminRegionSouthUpperEgyptRedSea,
    'إقليم مطروح' => l10n.adminRegionMatrouh,
    _ => languageCode == 'ar' ? region : '',
  };

  String governorateName(String governorate) => switch (governorate) {
    'القاهرة' => l10n.governorateCairo,
    'الجيزة' => l10n.governorateGiza,
    'القليوبية' => l10n.governorateQalyubia,
    'الإسكندرية' => l10n.governorateAlexandria,
    'البحيرة' => l10n.governorateBeheira,
    'مطروح' => l10n.governorateMatrouh,
    'الدقهلية' => l10n.governorateDakahlia,
    'الشرقية' => l10n.governorateSharqia,
    'الغربية' => l10n.governorateGharbia,
    'المنوفية' => l10n.governorateMonufia,
    'كفر الشيخ' => l10n.governorateKafrElSheikh,
    'دمياط' => l10n.governorateDamietta,
    'بورسعيد' => l10n.governoratePortSaid,
    'الإسماعيلية' => l10n.governorateIsmailia,
    'السويس' => l10n.governorateSuez,
    'شمال سيناء' => l10n.governorateNorthSinai,
    'جنوب سيناء' => l10n.governorateSouthSinai,
    'البحر الأحمر' => l10n.governorateRedSea,
    'الفيوم' => l10n.governorateFayoum,
    'بني سويف' => l10n.governorateBeniSuef,
    'المنيا' => l10n.governorateMinya,
    'أسيوط' => l10n.governorateAssiut,
    'سوهاج' => l10n.governorateSohag,
    'قنا' => l10n.governorateQena,
    'الأقصر' => l10n.governorateLuxor,
    'أسوان' => l10n.governorateAswan,
    'الوادي الجديد' => l10n.governorateNewValley,
    _ => '',
  };

  String lineName(String lineId) => switch (lineId) {
    'm1' => l10n.adminLineOne,
    'm2' => l10n.adminLineTwo,
    'm3' => l10n.adminLineThree,
    _ => lineId,
  };

  String stationName(RealMetroStation station) =>
      isArabic ? arabicStationNames[station.name] ?? '' : station.name;
}

const arabicStationNames = <String, String>{
  'Helwan': 'حلوان',
  'Ain Helwan': 'عين حلوان',
  'Helwan University': 'جامعة حلوان',
  'Wadi Hof': 'وادي حوف',
  'Hadayek Helwan': 'حدائق حلوان',
  'El-Maasara': 'المعصرة',
  'Tora El-Asmant': 'طرة الأسمنت',
  'Kozzika': 'كوتسيكا',
  'Tora El-Balad': 'طرة البلد',
  'Sakanat El-Maadi': 'ثكنات المعادي',
  'Maadi': 'المعادي',
  'Hadayek El-Maadi': 'حدائق المعادي',
  'Dar El-Salam': 'دار السلام',
  'El-Zahraa': 'الزهراء',
  'Mar Girgis': 'مار جرجس',
  'El-Malek El-Saleh': 'الملك الصالح',
  'Al-Sayeda Zeinab': 'السيدة زينب',
  'Saad Zaghloul': 'سعد زغلول',
  'Sadat': 'السادات',
  'Nasser': 'جمال عبد الناصر',
  'Orabi': 'عرابي',
  'El-Shohadaa (Ramses)': 'الشهداء (رمسيس)',
  'Ghamra': 'غمرة',
  'El-Demerdash': 'الدمرداش',
  'Manshiet El-Sadr': 'منشية الصدر',
  'Kobri El-Qobba': 'كوبري القبة',
  'Hammamat El-Qobba': 'حمامات القبة',
  'Saray El-Qobba': 'سراي القبة',
  'Hadayek El-Zaitoun': 'حدائق الزيتون',
  'Helmeyet El-Zaitoun': 'حلمية الزيتون',
  'El-Matareyya': 'المطرية',
  'Ain Shams': 'عين شمس',
  'Ezbet El-Nakhl': 'عزبة النخل',
  'El-Marg': 'المرج',
  'New El-Marg': 'المرج الجديدة',
  'Shubra El-Kheima': 'شبرا الخيمة',
  'Kolleyyet El-Zeraa': 'كلية الزراعة',
  'El-Mazallat': 'المظلات',
  'El-Khalafawy': 'الخلفاوي',
  'St. Teresa': 'سانت تريزا',
  'Rod El-Farag': 'روض الفرج',
  'Massara': 'مسرة',
  'Attaba': 'العتبة',
  'Mohamed Naguib': 'محمد نجيب',
  'Opera': 'الأوبرا',
  'Dokki': 'الدقي',
  'El-Bohoth': 'البحوث',
  'Cairo University': 'جامعة القاهرة',
  'Faisal': 'فيصل',
  'Giza': 'الجيزة',
  'Omm El-Misryeen': 'أم المصريين',
  'Sakiat Mekki': 'ساقية مكي',
  'El-Mounib': 'المنيب',
  'Adly Mansour': 'عدلي منصور',
  'El Haykestep': 'الهايكستب',
  'Omar Ebn Elkhatab': 'عمر بن الخطاب',
  'Qubaa': 'قباء',
  'Hesham Barakat': 'هشام بركات',
  'El Nozha': 'النزهة',
  'El Shams Club': 'نادي الشمس',
  'Alf Maskan': 'ألف مسكن',
  'Heliopolis': 'هليوبوليس',
  'Haroun': 'هارون',
  'Al Ahram': 'الأهرام',
  'Koleyet El-Banat': 'كلية البنات',
  'Stadium': 'الاستاد',
  'Fair Zone': 'أرض المعارض',
  'Abbassia': 'العباسية',
  'Abdou Pasha': 'عبده باشا',
  'El Geish': 'الجيش',
  'Bab El-Shaaria': 'باب الشعرية',
  'Masbero': 'ماسبيرو',
  'Safaa Hegazy': 'صفاء حجازي',
  'Kit Kat': 'الكيت كات',
  'Sudan': 'السودان',
  'Imbaba': 'إمبابة',
  'Al-Bohy': 'البوهي',
  'Al-Kawmeia': 'القومية',
  'Ring Road': 'الطريق الدائري',
  'Rod El-Farag Axis': 'محور روض الفرج',
};
