import 'package:flutter/widgets.dart';

import '../data/real_stations.dart';

class AdminStrings {
  const AdminStrings._(this.languageCode);

  factory AdminStrings.of(BuildContext context) =>
      AdminStrings._(Localizations.localeOf(context).languageCode);

  final String languageCode;
  bool get isArabic => languageCode == 'ar';

  String _text({
    required String ar,
    required String en,
    required String fr,
    required String de,
    required String it,
  }) => switch (languageCode) {
    'ar' => ar,
    'fr' => fr,
    'de' => de,
    'it' => it,
    _ => en,
  };

  String get title => _text(
    ar: 'لوحة تحكم TransitSync',
    en: 'TransitSync Admin',
    fr: 'Administration TransitSync',
    de: 'TransitSync-Verwaltung',
    it: 'Amministrazione TransitSync',
  );
  String get overview => _text(
    ar: 'نظرة عامة',
    en: 'Overview',
    fr: 'Vue d’ensemble',
    de: 'Übersicht',
    it: 'Panoramica',
  );
  String get stations => _text(
    ar: 'المحطات',
    en: 'Stations',
    fr: 'Stations',
    de: 'Stationen',
    it: 'Stazioni',
  );
  String get users => _text(
    ar: 'المستخدمون',
    en: 'Users',
    fr: 'Utilisateurs',
    de: 'Benutzer',
    it: 'Utenti',
  );
  String get settings => _text(
    ar: 'الإعدادات',
    en: 'Settings',
    fr: 'Paramètres',
    de: 'Einstellungen',
    it: 'Impostazioni',
  );
  String get adminSettings => _text(
    ar: 'إعدادات الإدارة',
    en: 'Admin Settings',
    fr: 'Paramètres d’administration',
    de: 'Admin-Einstellungen',
    it: 'Impostazioni amministratore',
  );
  String get signOut => _text(
    ar: 'تسجيل الخروج',
    en: 'Sign out',
    fr: 'Déconnexion',
    de: 'Abmelden',
    it: 'Esci',
  );
  String get cairoMetroStations => _text(
    ar: 'محطات مترو القاهرة',
    en: 'Cairo Metro stations',
    fr: 'Stations du métro du Caire',
    de: 'Kairoer Metrostationen',
    it: 'Stazioni della metropolitana del Cairo',
  );
  String get addRealStation => _text(
    ar: 'إضافة محطة حقيقية',
    en: 'Add real station',
    fr: 'Ajouter une station réelle',
    de: 'Echte Station hinzufügen',
    it: 'Aggiungi stazione reale',
  );
  String get editStation => _text(
    ar: 'تعديل المحطة',
    en: 'Edit station',
    fr: 'Modifier la station',
    de: 'Station bearbeiten',
    it: 'Modifica stazione',
  );
  String get deleteStation => _text(
    ar: 'حذف المحطة؟',
    en: 'Delete station?',
    fr: 'Supprimer la station ?',
    de: 'Station löschen?',
    it: 'Eliminare la stazione?',
  );
  String get cancel => _text(
    ar: 'إلغاء',
    en: 'Cancel',
    fr: 'Annuler',
    de: 'Abbrechen',
    it: 'Annulla',
  );
  String get delete => _text(
    ar: 'حذف',
    en: 'Delete',
    fr: 'Supprimer',
    de: 'Löschen',
    it: 'Elimina',
  );
  String get save => _text(
    ar: 'حفظ',
    en: 'Save',
    fr: 'Enregistrer',
    de: 'Speichern',
    it: 'Salva',
  );
  String get realStationName => _text(
    ar: 'اسم المحطة الحقيقي',
    en: 'Real station name',
    fr: 'Nom de la station réelle',
    de: 'Name der echten Station',
    it: 'Nome della stazione reale',
  );
  String get enterStationName => _text(
    ar: 'أدخل اسم المحطة',
    en: 'Enter a station name',
    fr: 'Saisissez un nom de station',
    de: 'Stationsnamen eingeben',
    it: 'Inserisci il nome della stazione',
  );
  String get metroLine => _text(
    ar: 'خط المترو',
    en: 'Metro line',
    fr: 'Ligne de métro',
    de: 'Metrolinie',
    it: 'Linea della metropolitana',
  );
  String get noStations => _text(
    ar: 'لا توجد محطات بعد.',
    en: 'No stations yet.',
    fr: 'Aucune station pour le moment.',
    de: 'Noch keine Stationen.',
    it: 'Nessuna stazione per ora.',
  );
  String get realStationsLabel => _text(
    ar: 'محطات حقيقية',
    en: 'Real stations',
    fr: 'Stations réelles',
    de: 'Echte Stationen',
    it: 'Stazioni reali',
  );
  String get metroLinesLabel => _text(
    ar: 'خطوط المترو',
    en: 'Metro lines',
    fr: 'Lignes de métro',
    de: 'Metrolinien',
    it: 'Linee della metropolitana',
  );
  String get linesSection =>
      _text(ar: 'الخطوط', en: 'Lines', fr: 'Lignes', de: 'Linien', it: 'Linee');
  String get noUsers => _text(
    ar: 'لا يوجد مستخدمون بعد - سيظهر المستخدمون الحقيقيون بعد ربط الباك إند',
    en: 'No users yet - real users will appear after backend',
    fr: 'Aucun utilisateur pour le moment. Les utilisateurs apparaîtront après la connexion du serveur.',
    de: 'Noch keine Benutzer. Echte Benutzer erscheinen nach der Backend-Anbindung.',
    it: 'Ancora nessun utente. Gli utenti reali appariranno dopo il collegamento al backend.',
  );
  String get email => _text(
    ar: 'البريد الإلكتروني',
    en: 'Email',
    fr: 'E-mail',
    de: 'E-Mail',
    it: 'E-mail',
  );
  String get password => _text(
    ar: 'كلمة المرور',
    en: 'Password',
    fr: 'Mot de passe',
    de: 'Passwort',
    it: 'Password',
  );
  String get signIn => _text(
    ar: 'تسجيل الدخول',
    en: 'Sign in',
    fr: 'Se connecter',
    de: 'Anmelden',
    it: 'Accedi',
  );
  String get invalidCredentials => _text(
    ar: 'بيانات دخول الإدارة غير صحيحة',
    en: 'Invalid admin credentials',
    fr: 'Identifiants administrateur incorrects',
    de: 'Ungültige Admin-Anmeldedaten',
    it: 'Credenziali amministratore non valide',
  );
  String get couldNotLoadStations => _text(
    ar: 'تعذر تحميل المحطات، يرجى المحاولة لاحقًا',
    en: 'Could not load stations; please try again',
    fr: 'Impossible de charger les stations. Réessayez plus tard.',
    de: 'Stationen konnten nicht geladen werden. Bitte später erneut versuchen.',
    it: 'Impossibile caricare le stazioni. Riprova più tardi.',
  );
  String get couldNotLoadStationData => _text(
    ar: 'تعذر تحميل بيانات المحطات، يرجى المحاولة لاحقًا',
    en: 'Could not load station data; please try again',
    fr: 'Impossible de charger les données des stations. Réessayez plus tard.',
    de: 'Stationsdaten konnten nicht geladen werden. Bitte später erneut versuchen.',
    it: 'Impossibile caricare i dati delle stazioni. Riprova più tardi.',
  );
  String get cairoMetroThreeLines => _text(
    ar: 'مترو القاهرة - 3 خطوط',
    en: 'Cairo Metro · 3 lines',
    fr: 'Métro du Caire · 3 lignes',
    de: 'Kairoer Metro · 3 Linien',
    it: 'Metro del Cairo · 3 linee',
  );

  String stationCount(int count) {
    return switch (languageCode) {
      'ar' => '$count محطة',
      'fr' => '$count ${count == 1 ? 'station' : 'stations'}',
      'de' => '$count ${count == 1 ? 'Station' : 'Stationen'}',
      'it' => '$count ${count == 1 ? 'stazione' : 'stazioni'}',
      _ => '$count ${count == 1 ? 'station' : 'stations'}',
    };
  }

  String realStationCount(int count) => switch (languageCode) {
    'ar' => '$count محطة حقيقية',
    'fr' => '$count ${count == 1 ? 'station réelle' : 'stations réelles'}',
    'de' => '$count echte ${count == 1 ? 'Station' : 'Stationen'}',
    'it' => '$count ${count == 1 ? 'stazione reale' : 'stazioni reali'}',
    _ => '$count ${count == 1 ? 'real station entry' : 'real station entries'}',
  };

  String lineName(String lineId) {
    final order = switch (languageCode) {
      'ar' => ['الخط الأول', 'الخط الثاني', 'الخط الثالث'],
      'fr' => ['Ligne 1', 'Ligne 2', 'Ligne 3'],
      'de' => ['Linie 1', 'Linie 2', 'Linie 3'],
      'it' => ['Linea 1', 'Linea 2', 'Linea 3'],
      _ => null,
    };
    final lineIndex = switch (lineId) {
      'm1' => 0,
      'm2' => 1,
      'm3' => 2,
      _ => -1,
    };
    if (lineIndex < 0) return lineId;
    return order?[lineIndex] ?? realMetroLines[lineIndex].name;
  }

  String stationName(RealMetroStation station) => isArabic
      ? arabicStationNames[station.name] ?? station.name
      : station.name;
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
