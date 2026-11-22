import 'package:flutter/foundation.dart';

/// A name that exists in several languages (for example a station).
/// Falls back to English, then to any available value.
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
    return values[languageCode] ?? values['en'] ?? values.values.first;
  }
}
