import 'package:flutter/material.dart';

import '../models/localized_text.dart';
import '../utils/context_extensions.dart';
import '../utils/metro_station_utils.dart';

final _stationLetters = RegExp(r'\p{L}', unicode: true);
final _stationNumbersOnly = RegExp(r'^\p{N}+$', unicode: true);
final _stationSymbols = RegExp(r'\p{S}', unicode: true);

bool isUsableStationName(String name) {
  final candidate = name.trim();
  final hasControlCharacter = candidate.runes.any(
    (rune) => rune < 0x20 || rune == 0x7f || rune == 0xfffd,
  );
  return candidate.isNotEmpty &&
      !candidate.toLowerCase().contains('unnamed') &&
      !_stationNumbersOnly.hasMatch(candidate) &&
      _stationLetters.hasMatch(candidate) &&
      !_stationSymbols.hasMatch(candidate) &&
      !candidate.contains('?') &&
      !hasControlCharacter;
}

String stationDisplayName(
  BuildContext context,
  String name, {
  String? fallbackName,
}) {
  final stationTypeName = _knownStationTypeName(context, name);
  if (stationTypeName != null) return stationTypeName;
  if (isUsableStationName(name)) {
    final trimmed = name.trim();
    if (context.langCode == 'ar') return trimmed;
    final fallback = fallbackName?.trim() ?? '';
    final englishFallback =
        _stationLetters.hasMatch(fallback) &&
            !_stationArabicLetters.hasMatch(fallback)
        ? fallback
        : '';
    return LocalizedText({
      'ar': trimmed,
      if (englishFallback.isNotEmpty) 'en': englishFallback,
    }).of(context.langCode);
  }
  final fallback = fallbackName?.trim() ?? '';
  final fallbackTypeName = _knownStationTypeName(context, fallback);
  if (fallbackTypeName != null) return fallbackTypeName;
  if (!isUsableStationName(fallback)) return '';
  if (context.langCode == 'ar') return fallback;
  final englishFallback =
      _stationLetters.hasMatch(fallback) &&
          !_stationArabicLetters.hasMatch(fallback)
      ? fallback
      : '';
  return LocalizedText({
    'ar': fallback,
    if (englishFallback.isNotEmpty) 'en': englishFallback,
  }).of(context.langCode);
}

final _stationArabicLetters = RegExp(r'[\u0600-\u06ff]');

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
    'busstop' => context.l10n.stationBusName,
    'tram' ||
    'stationtram' ||
    'tramstation' ||
    'tramstop' => context.l10n.stationTramName,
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
