class AiMetrics {
  const AiMetrics({
    required this.modelName,
    required this.calendarModelName,
    required this.dataSource,
    required this.trainPeriod,
    required this.testMetrics,
    required this.calendarTestMetrics,
    required this.sklearnVersion,
  });

  factory AiMetrics.fromJson(Map<String, dynamic> json) {
    final trainPeriod = json['train_period'];
    if (json['model_name'] is! String ||
        json['calendar_model_name'] is! String ||
        json['data_source'] is! String ||
        trainPeriod is! List ||
        trainPeriod.length != 2 ||
        trainPeriod.any((value) => value is! String) ||
        json['sklearn_version'] is! String) {
      throw const FormatException('Invalid AI metrics document');
    }
    return AiMetrics(
      modelName: json['model_name'] as String,
      calendarModelName: json['calendar_model_name'] as String,
      dataSource: json['data_source'] as String,
      trainPeriod: trainPeriod.cast<String>(),
      testMetrics: _metricMap(json['test_metrics'], 'test_metrics'),
      calendarTestMetrics: _metricMap(
        json['calendar_test_metrics'],
        'calendar_test_metrics',
      ),
      sklearnVersion: json['sklearn_version'] as String,
    );
  }

  final String modelName;
  final String calendarModelName;
  final String dataSource;
  final List<String> trainPeriod;
  final Map<String, double> testMetrics;
  final Map<String, double> calendarTestMetrics;
  final String sklearnVersion;

  static Map<String, double> _metricMap(Object? value, String field) {
    if (value is! Map<String, dynamic>) {
      throw FormatException('Invalid AI metric group: $field');
    }
    return value.map((key, rawValue) {
      if (rawValue is! num || !rawValue.isFinite) {
        throw FormatException('Invalid AI metric value: $field.$key');
      }
      return MapEntry(key, rawValue.toDouble());
    });
  }
}

class ModelComparisonRow {
  const ModelComparisonRow({
    required this.model,
    required this.split,
    required this.mae,
    required this.rmse,
    required this.r2,
    required this.wapePercent,
  });

  factory ModelComparisonRow.fromCsv(Map<String, String> row) =>
      ModelComparisonRow(
        model: _required(row, 'model'),
        split: _required(row, 'split'),
        mae: _number(row, 'MAE'),
        rmse: _number(row, 'RMSE'),
        r2: _number(row, 'R2'),
        wapePercent: _number(row, 'WAPE_%'),
      );

  final String model;
  final String split;
  final double mae;
  final double rmse;
  final double r2;
  final double wapePercent;
}

class PeakHourRow {
  const PeakHourRow({
    required this.routeId,
    required this.peakHours,
    required this.averagePassengers,
  });

  factory PeakHourRow.fromCsv(Map<String, String> row) => PeakHourRow(
    routeId: _required(row, 'route_id'),
    peakHours: [
      _integer(row, 'peak_hour_1'),
      _integer(row, 'peak_hour_2'),
      _integer(row, 'peak_hour_3'),
    ],
    averagePassengers: [
      _number(row, 'avg_passengers_1'),
      _number(row, 'avg_passengers_2'),
      _number(row, 'avg_passengers_3'),
    ],
  );

  final String routeId;
  final List<int> peakHours;
  final List<double> averagePassengers;
}

class RouteRankingRow {
  const RouteRankingRow({
    required this.routeId,
    required this.routeName,
    required this.totalPassengers,
    required this.averagePerHour,
    required this.maximumInOneHour,
    required this.averagePerDay,
  });

  factory RouteRankingRow.fromCsv(Map<String, String> row) => RouteRankingRow(
    routeId: _required(row, 'route_id'),
    routeName: _required(row, 'route_name'),
    totalPassengers: _number(row, 'total_passengers'),
    averagePerHour: _number(row, 'avg_per_hour'),
    maximumInOneHour: _number(row, 'max_in_one_hour'),
    averagePerDay: _number(row, 'avg_per_day'),
  );

  final String routeId;
  final String routeName;
  final double totalPassengers;
  final double averagePerHour;
  final double maximumInOneHour;
  final double averagePerDay;
}

class AiResultsBundle {
  const AiResultsBundle({
    required this.metrics,
    required this.modelComparison,
    required this.peakHours,
    required this.routeRanking,
  });

  final AiMetrics metrics;
  final List<ModelComparisonRow> modelComparison;
  final List<PeakHourRow> peakHours;
  final List<RouteRankingRow> routeRanking;
}

class TransitSource {
  const TransitSource({
    required this.id,
    required this.name,
    required this.publisher,
    required this.url,
    required this.license,
    required this.type,
    required this.retrievedAt,
    this.notes,
  });

  factory TransitSource.fromJson(Map<String, dynamic> json) {
    if (json['id'] is! String ||
        json['name'] is! String ||
        json['publisher'] is! String ||
        json['url'] is! String ||
        json['license'] is! String ||
        json['type'] is! String ||
        json['retrieved_at'] is! String ||
        (json['notes'] != null && json['notes'] is! String)) {
      throw const FormatException('Invalid transit source configuration');
    }
    return TransitSource(
      id: json['id'] as String,
      name: json['name'] as String,
      publisher: json['publisher'] as String,
      url: json['url'] as String,
      license: json['license'] as String,
      type: json['type'] as String,
      retrievedAt: json['retrieved_at'] as String,
      notes: json['notes'] as String?,
    );
  }

  final String id;
  final String name;
  final String publisher;
  final String url;
  final String license;
  final String type;
  final String retrievedAt;
  final String? notes;
}

class SourceConfiguration {
  const SourceConfiguration({
    required this.transitSources,
    required this.aiDataSource,
  });

  factory SourceConfiguration.fromJson(Map<String, dynamic> json) {
    final sources = json['transit_sources'];
    if (sources is! List ||
        sources.any((source) => source is! Map<String, dynamic>) ||
        json['ai_data_source'] is! String) {
      throw const FormatException('Invalid source configuration');
    }
    return SourceConfiguration(
      transitSources: sources
          .cast<Map<String, dynamic>>()
          .map(TransitSource.fromJson)
          .toList(),
      aiDataSource: json['ai_data_source'] as String,
    );
  }

  final List<TransitSource> transitSources;
  final String aiDataSource;
}

String _required(Map<String, String> row, String key) {
  final value = row[key];
  if (value == null || value.isEmpty) {
    throw FormatException('Missing CSV value: $key');
  }
  return value;
}

double _number(Map<String, String> row, String key) {
  final value = double.tryParse(_required(row, key));
  if (value == null || !value.isFinite) {
    throw FormatException('Invalid CSV number: $key');
  }
  return value;
}

int _integer(Map<String, String> row, String key) {
  final value = int.tryParse(_required(row, key));
  if (value == null) throw FormatException('Invalid CSV integer: $key');
  return value;
}
