import 'package:flutter/material.dart';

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

String stationDisplayName(BuildContext context, String name) {
  final stationTypeName = _knownStationTypeName(context, name);
  if (stationTypeName != null) return stationTypeName;
  return isUsableStationName(name)
      ? name.trim()
      : context.l10n.stationWithoutName;
}

String metroStationDisplayName(BuildContext context, String name) {
  final cleanedName = cleanMetroStationName(name);
  return cleanedName.isEmpty ? context.l10n.stationWithoutName : cleanedName;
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
    required this.englishOnly,
    this.englishName,
    this.style,
    this.maxLines,
  });

  final String name;
  final bool englishOnly;
  final String? englishName;
  final TextStyle? style;
  final int? maxLines;

  @override
  Widget build(BuildContext context) {
    final english = englishName?.trim();
    final hasEnglishName = english != null && english.isNotEmpty;
    final preferredName = context.langCode == 'ar' && isUsableStationName(name)
        ? name
        : hasEnglishName
        ? english
        : name;
    final displayName = stationDisplayName(context, preferredName);
    final hasUsableName = isUsableStationName(preferredName);
    final isKnownType = _knownStationTypeName(context, preferredName) != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          displayName,
          style: style,
          maxLines: maxLines,
          overflow: TextOverflow.clip,
        ),
        if (hasUsableName &&
            !isKnownType &&
            !hasEnglishName &&
            englishOnly &&
            context.langCode == 'ar')
          Text(
            context.l10n.stationEnglishOnly,
            style: context.text.labelSmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
      ],
    );
  }
}
