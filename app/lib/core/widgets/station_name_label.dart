import 'package:flutter/material.dart';

import '../utils/context_extensions.dart';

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
    final displayName = stationDisplayName(context, name);
    final hasUsableName = isUsableStationName(name);
    final isKnownType = _knownStationTypeName(context, name) != null;
    final english = englishName?.trim();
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
        if (english != null &&
            english.isNotEmpty &&
            english != displayName) ...[
          const SizedBox(height: 4),
          Text(
            english,
            style: context.text.bodySmall?.copyWith(
              color: context.colors.onSurfaceVariant,
              height: 1.5,
            ),
            maxLines: 2,
            overflow: TextOverflow.clip,
          ),
        ],
        if (hasUsableName &&
            !isKnownType &&
            english == null &&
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
