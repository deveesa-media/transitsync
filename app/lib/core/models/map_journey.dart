class MapJourney {
  const MapJourney({required this.segments});

  final List<MapJourneySegment> segments;
}

class MapJourneySegment {
  const MapJourneySegment({
    required this.fromName,
    required this.toName,
    required this.line,
    this.fromCode,
    this.toCode,
  });

  final String fromName;
  final String toName;
  final String line;
  final String? fromCode;
  final String? toCode;
}
