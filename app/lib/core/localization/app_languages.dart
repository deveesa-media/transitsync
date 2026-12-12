import 'package:flutter/material.dart';
import 'package:app/l10n/generated/app_localizations.dart';

typedef AppLanguage = ({String code, String name});

const appLanguages = <AppLanguage>[
  (code: 'ar', name: 'العربية'),
  (code: 'en', name: 'English'),
  (code: 'fr', name: 'Français'),
  (code: 'de', name: 'Deutsch'),
  (code: 'it', name: 'Italiano'),
];

const appSupportedLocales = <Locale>[
  Locale('ar'),
  Locale('en'),
  Locale('fr'),
  Locale('de'),
  Locale('it'),
];

String appLanguageLabel(AppLocalizations l10n, String languageCode) =>
    switch (languageCode) {
      'ar' => l10n.languageOptionArabic,
      'en' => l10n.languageOptionEnglish,
      'fr' => l10n.languageOptionFrench,
      'de' => l10n.languageOptionGerman,
      'it' => l10n.languageOptionItalian,
      _ => '',
    };
