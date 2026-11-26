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
  return isUsableStationName(name)
      ? name.trim()
      : context.l10n.stationWithoutName;
}

class StationNameLabel extends StatelessWidget {
  const StationNameLabel({
    super.key,
    required this.name,
    required this.englishOnly,
    this.style,
    this.maxLines,
  });

  final String name;
  final bool englishOnly;
  final TextStyle? style;
  final int? maxLines;

  @override
  Widget build(BuildContext context) {
    final displayName = stationDisplayName(context, name);
    final hasUsableName = isUsableStationName(name);
    return Wrap(
      spacing: 6,
      runSpacing: 2,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          displayName,
          style: style,
          maxLines: maxLines,
          overflow: TextOverflow.ellipsis,
        ),
        if (hasUsableName && englishOnly && context.langCode == 'ar')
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
