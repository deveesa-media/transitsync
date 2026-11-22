import 'package:flutter/material.dart';

import '../../l10n/generated/app_localizations.dart';
import '../theme/app_colors.dart';

export '../../l10n/generated/app_localizations.dart' show AppLocalizations;

extension BuildContextX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
  String get langCode => Localizations.localeOf(this).languageCode;
  TransitColors get transit => Theme.of(this).extension<TransitColors>()!;
  TextTheme get text => Theme.of(this).textTheme;
  ColorScheme get colors => Theme.of(this).colorScheme;
}
