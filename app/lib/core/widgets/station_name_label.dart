import 'package:flutter/material.dart';

import '../utils/arabic_normalize.dart';
import '../utils/context_extensions.dart';
import '../utils/metro_station_utils.dart';

final _stationLetters = RegExp(r'\p{L}', unicode: true);
final _stationArabicLetters = RegExp(r'[\u0621-\u064a]');
final _stationLatinLetters = RegExp(r'[A-Za-z]');
final _stationNumbersOnly = RegExp(r'^\p{N}+$', unicode: true);
final _stationSymbols = RegExp(r'\p{S}', unicode: true);

bool isUsableStationName(String name) {
  final candidate = name.trim();
  final normalized = candidate.toLowerCase();
  const badAutoTranslationFragments = ['ث وف', 'يجيبتيان', 'ديستريكت'];
  final hasControlCharacter = candidate.runes.any(
    (rune) => rune < 0x20 || rune == 0x7f || rune == 0xfffd,
  );
  return candidate.isNotEmpty &&
      normalized != 'عنصر بدون اسم' &&
      normalized != 'محطة بدون اسم' &&
      normalized != 'unknown' &&
      !normalized.startsWith('csv_station') &&
      !normalized.contains('unnamed') &&
      !badAutoTranslationFragments.any(normalized.contains) &&
      !RegExp(
        r'\b(?:egyptian\s+)?pounds?\s+to\b',
        caseSensitive: false,
      ).hasMatch(candidate) &&
      !_stationNumbersOnly.hasMatch(candidate) &&
      _stationLetters.hasMatch(candidate) &&
      !_stationSymbols.hasMatch(candidate) &&
      !candidate.contains('?') &&
      !hasControlCharacter;
}

String stationNameGovernorateKey(String name, String governorate) {
  final normalizedName = normalizeArabic(name);
  final normalizedGovernorate = normalizeArabic(governorate);
  return '$normalizedName\u0000$normalizedGovernorate';
}

String stationDisplayName(
  BuildContext context,
  String name, {
  String? fallbackName,
}) {
  for (final part in [...name.split(';'), ?fallbackName]) {
    final stationTypeName = _knownStationTypeName(context, part);
    if (stationTypeName != null) return stationTypeName;
  }

  final candidates = context.langCode == 'ar'
      ? _matchingNameParts(name, _stationArabicLetters, arabic: true)
      : [
          ..._matchingNameParts(name, _stationLatinLetters, arabic: false),
          ..._matchingNameParts(
            fallbackName ?? '',
            _stationLatinLetters,
            arabic: false,
          ),
        ];
  final candidate = candidates.where(isUsableStationName).firstOrNull;
  if (candidate != null) return candidate;
  return '';
}

List<String> _matchingNameParts(
  String name,
  RegExp scriptLetters, {
  required bool arabic,
}) {
  return name
      .split(';')
      .map((part) => _cleanNamePart(part, arabic: arabic))
      .where((part) => scriptLetters.hasMatch(part))
      .toList(growable: false);
}

String _cleanNamePart(String name, {required bool arabic}) {
  final otherScriptLetters = arabic
      ? RegExp(r'[A-Za-z\u0400-\u052f]+')
      : RegExp(r'[\u0621-\u064a\u0400-\u052f]+');
  return name
      .replaceAll(otherScriptLetters, ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
}

String metroStationDisplayName(
  BuildContext context,
  String name, {
  String? fallbackName,
}) {
  final cleanedName = cleanMetroStationName(name);
  if (cleanedName.isNotEmpty) {
    return stationDisplayName(context, cleanedName, fallbackName: fallbackName);
  }
  final fallback = cleanMetroStationName(fallbackName ?? '');
  return fallback.isNotEmpty ? stationDisplayName(context, fallback) : '';
}

String? _knownStationTypeName(BuildContext context, String name) {
  final code = name.trim().toLowerCase().replaceAll(RegExp(r'[\s_-]+'), '');
  return switch (code) {
    'bus' ||
    'stationbus' ||
    'busstation' ||
    'busstop' => context.l10n.stationMetroName,
    'tram' || 'stationtram' || 'tramstation' || 'tramstop' => '',
    'ferry' || 'stationferry' || 'ferrystation' => '',
    'metro' ||
    'stationmetro' ||
    'metrostation' ||
    'subway' => context.l10n.stationMetroName,
    _ => null,
  };
}

class StationNameLabel extends StatelessWidget {
  const StationNameLabel({
    super.key,
    required this.name,
    this.fallbackName,
    this.style,
    this.maxLines,
  });

  final String name;
  final String? fallbackName;
  final TextStyle? style;
  final int? maxLines;

  @override
  Widget build(BuildContext context) {
    return Text(
      stationDisplayName(context, name, fallbackName: fallbackName),
      style: style,
      maxLines: maxLines,
      overflow: TextOverflow.ellipsis,
    );
  }
}
