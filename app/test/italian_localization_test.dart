import 'dart:convert';
import 'dart:io';

import 'package:app/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'Italian localization has every key and loads translated messages',
    () async {
      final english = jsonDecode(
        File('lib/l10n/app_en.arb').readAsStringSync(),
      ) as Map<String, dynamic>;
      final italian = jsonDecode(
        File('lib/l10n/app_it.arb').readAsStringSync(),
      ) as Map<String, dynamic>;

      expect(italian.keys.toSet(), english.keys.toSet());

      final localizations = await AppLocalizations.delegate.load(
        const Locale('it'),
      );
      expect(localizations.appName, 'TransitSync');
      expect(localizations.onboardingLanguageTitle, isNotEmpty);
      expect(localizations.trustedContactsPhone, isNotEmpty);
      expect(localizations.waitMinutes(3), isNotEmpty);
    },
  );
}
