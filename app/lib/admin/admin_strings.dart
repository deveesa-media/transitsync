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
    ar: 'لم تُربط بيانات المستخدمين بالباك إند بعد.',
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
  String get serverAdminToken => _text(
    ar: 'رمز دخول الخادم للإدارة',
    en: 'Server admin access token',
    fr: 'Jeton administrateur du serveur',
    de: 'Server-Admin-Zugriffstoken',
    it: 'Token di accesso amministratore',
  );
  String get serverAdminTokenHelp => _text(
    ar: 'أدخل الرمز المُعدّ في TRANSITSYNC_ADMIN_TOKEN على الخادم.',
    en: 'Enter the token configured as TRANSITSYNC_ADMIN_TOKEN on the server.',
    fr: 'Saisissez le jeton défini par TRANSITSYNC_ADMIN_TOKEN sur le serveur.',
    de: 'Gib das auf dem Server konfigurierte TRANSITSYNC_ADMIN_TOKEN ein.',
    it: 'Inserisci il token configurato come TRANSITSYNC_ADMIN_TOKEN sul server.',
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
  String get adminServerUnavailable => _text(
    ar: 'تعذر الاتصال بخادم الإدارة. تحقق من الاتصال وحاول مجددًا.',
    en: 'Could not reach the admin server. Check your connection and try again.',
    fr: 'Serveur administratif inaccessible. Vérifiez la connexion et réessayez.',
    de: 'Admin-Server nicht erreichbar. Verbindung prüfen und erneut versuchen.',
    it: 'Server amministrativo non raggiungibile. Controlla la connessione e riprova.',
  );
  String get liveEventsTitle => _text(
    ar: 'التحديثات المباشرة',
    en: 'Live updates',
    fr: 'Mises à jour en direct',
    de: 'Live-Aktualisierungen',
    it: 'Aggiornamenti in tempo reale',
  );
  String get liveFeedUnavailable => _text(
    ar: 'التحديثات المباشرة غير متاحة. تحقق من رمز الخادم والاتصال.',
    en: 'Live updates are unavailable. Check the server token and connection.',
    fr: 'Mises à jour indisponibles. Vérifiez le jeton et la connexion.',
    de: 'Live-Updates nicht verfügbar. Token und Verbindung prüfen.',
    it: 'Aggiornamenti non disponibili. Verifica token e connessione.',
  );
  String get liveFeedEmpty => _text(
    ar: 'لا توجد تحديثات جديدة.',
    en: 'No recent updates.',
    fr: 'Aucune mise à jour récente.',
    de: 'Keine aktuellen Updates.',
    it: 'Nessun aggiornamento recente.',
  );
  String get newEventBadge =>
      _text(ar: 'جديد', en: 'NEW', fr: 'NOUVEAU', de: 'NEU', it: 'NUOVO');
  String get aiReportsTitle => _text(
    ar: 'بلاغات الرحلات والتأخير',
    en: 'Trip and delay reports',
    fr: 'Signalements de trajet et de retard',
    de: 'Fahrt- und Verspätungsmeldungen',
    it: 'Segnalazioni di viaggio e ritardo',
  );
  String get aiReportDelay => _text(
    ar: 'تأخير مُبلغ عنه',
    en: 'Reported delay',
    fr: 'Retard signalé',
    de: 'Gemeldete Verspätung',
    it: 'Ritardo segnalato',
  );
  String get aiReportArrival => _text(
    ar: 'وصول فعلي',
    en: 'Actual arrival',
    fr: 'Arrivée réelle',
    de: 'Tatsächliche Ankunft',
    it: 'Arrivo effettivo',
  );
  String get aiReportNoNote => _text(
    ar: 'لا توجد ملاحظة',
    en: 'No note',
    fr: 'Aucune note',
    de: 'Keine Notiz',
    it: 'Nessuna nota',
  );
  String minutesLabel(int count) => switch (languageCode) {
    'ar' =>
      count == 1
          ? 'دقيقة'
          : count == 2
          ? 'دقيقتان'
          : 'دقائق',
    'fr' => 'min',
    'de' => 'Min.',
    'it' => 'min',
    _ => count == 1 ? 'minute' : 'minutes',
  };
  String eventTitle(String eventType, String resource) =>
      switch ('$eventType:$resource') {
        'rating.created:rating' => _text(
          ar: 'تقييم جديد',
          en: 'New rating',
          fr: 'Nouvelle évaluation',
          de: 'Neue Bewertung',
          it: 'Nuova valutazione',
        ),
        'report.created:ai_report' => _text(
          ar: 'بلاغ رحلة جديد',
          en: 'New trip report',
          fr: 'Nouveau signalement de trajet',
          de: 'Neue Fahrtmeldung',
          it: 'Nuova segnalazione di viaggio',
        ),
        'report.created:station_crowd_report' => _text(
          ar: 'بلاغ ازدحام جديد',
          en: 'New crowd report',
          fr: 'Nouveau signalement d’affluence',
          de: 'Neue Auslastungsmeldung',
          it: 'Nuova segnalazione di affollamento',
        ),
        'journey.created:carbon_record' => _text(
          ar: 'رحلة جديدة',
          en: 'New journey',
          fr: 'Nouveau trajet',
          de: 'Neue Fahrt',
          it: 'Nuovo viaggio',
        ),
        _ => _text(
          ar: 'تحديث جديد',
          en: 'New update',
          fr: 'Nouvelle mise à jour',
          de: 'Neues Update',
          it: 'Nuovo aggiornamento',
        ),
      };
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
