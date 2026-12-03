import 'package:flutter/material.dart';

typedef AppLanguage = ({String code, String name});

const appLanguages = <AppLanguage>[
  (code: 'ar', name: 'العربية'),
  (code: 'en', name: 'English'),
  (code: 'es', name: 'Español'),
  (code: 'fr', name: 'Français'),
  (code: 'de', name: 'Deutsch'),
  (code: 'it', name: 'Italiano'),
];

const appSupportedLocales = <Locale>[
  Locale('ar'),
  Locale('en'),
  Locale('es'),
  Locale('fr'),
  Locale('de'),
  Locale('it'),
];
