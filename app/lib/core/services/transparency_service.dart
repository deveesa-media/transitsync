import '../models/transit_data.dart';

class SourceRecordCount {
  const SourceRecordCount({required this.source, required this.count});

  final DataSource source;
  final int count;
}

class TransparencyService {
  List<SourceRecordCount> countTransitRecords(TransitDataset dataset) {
    final counts = {for (final source in DataSource.values) source: 0};
    for (final station in dataset.stations) {
      counts.update(station.source, (count) => count + 1);
    }
    for (final line in dataset.lines) {
      counts.update(line.source, (count) => count + 1);
    }
    for (final route in dataset.routes) {
      counts.update(route.source, (count) => count + 1);
    }
    return [
      for (final source in DataSource.values)
        SourceRecordCount(source: source, count: counts[source]!),
    ];
  }

  double percentage(int count, int total) =>
      total == 0 ? 0 : count * 100 / total;
}
