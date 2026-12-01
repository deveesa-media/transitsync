import 'package:flutter/material.dart';

import '../utils/context_extensions.dart';
import '../utils/metro_station_utils.dart';

final _stationLetters = RegExp(r'\p{L}', unicode: true);
final _stationNumbersOnly = RegExp(r'^\p{N}+$', unicode: true);
final _stationSymbols = RegExp(r'\p{S}', unicode: true);
final _arabicStationLetters = RegExp(r'[\u0600-\u06FF]');
final _latinStationLetters = RegExp(r'[A-Za-z]');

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
    this.style,
    this.maxLines,
  });

  final String name;
  final TextStyle? style;
  final int? maxLines;

  @override
  Widget build(BuildContext context) {
    return Text(
      _arabicStationDisplayName(context, name),
      style: style,
      maxLines: maxLines,
      overflow: TextOverflow.ellipsis,
    );
  }
}

String _arabicStationDisplayName(BuildContext context, String name) {
  final stationTypeName = _knownStationTypeName(context, name);
  if (stationTypeName != null) return stationTypeName;
  final candidate = name.trim();
  if (isUsableStationName(candidate) &&
      _arabicStationLetters.hasMatch(candidate) &&
      !_latinStationLetters.hasMatch(candidate)) {
    return candidate;
  }
  return context.l10n.stationWithoutName;
}
