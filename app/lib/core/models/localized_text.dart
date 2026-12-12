import 'package:flutter/foundation.dart';

final _arabicLetters = RegExp(r'[\u0621-\u064a]');
final _latinLetters = RegExp(r'[A-Za-z]');
final _invalidName = RegExp(
  r'^(?:unknown|unnamed|csv_station)|^(?:عنصر بدون اسم|محطة بدون اسم)$|ث وف|يجيبتيان|ديستريكت',
  caseSensitive: false,
);

/// Localized text is shown only when the exact locale has a name in its script.
@immutable
class LocalizedText {
  const LocalizedText(this.values);

  factory LocalizedText.fromJson(Map<String, dynamic> json) {
    return LocalizedText(
      json.map((key, value) => MapEntry(key, value as String)),
    );
  }

  final Map<String, String> values;

  String of(String languageCode) {
    final isArabic = languageCode == 'ar';
    if (!isArabic && languageCode != 'en') return '';

    final expectedLetters = isArabic ? _arabicLetters : _latinLetters;
    final value = values[languageCode];
    if (value == null) return '';

    for (final part in value.split(';')) {
      final candidate = part
          .replaceAll(
            isArabic
                ? RegExp(
                    r'[^\u0621-\u064a\u064b-\u065f\u0670\u0671\p{N}\p{P}\s]',
                    unicode: true,
                  )
                : RegExp(r'[^A-Za-z0-9\p{P}\s]', unicode: true),
            ' ',
          )
          .replaceAll(RegExp(r'\s+'), ' ')
          .trim();
      if (expectedLetters.hasMatch(candidate) &&
          !_invalidName.hasMatch(candidate)) {
        return candidate;
      }
    }
    return '';
  }
}
