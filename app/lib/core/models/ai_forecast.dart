class AiForecastModel {
  const AiForecastModel({required this.name, required this.version});

  final String name;
  final String version;

  factory AiForecastModel.fromJson(Object? value) {
    final json = _jsonObject(value, 'model');
    return AiForecastModel(
      name: _requiredString(json['name'], 'model.name'),
      version: _requiredString(json['version'], 'model.version'),
    );
  }
}

class AiForecastMetrics {
  const AiForecastMetrics({
    required this.mae,
    required this.rmse,
    required this.wape,
  });

  final double mae;
  final double rmse;
  final double wape;

  factory AiForecastMetrics.fromJson(Object? value) {
    final json = _jsonObject(value, 'metrics');
    return AiForecastMetrics(
      mae: _number(json['mae'], 'metrics.mae'),
      rmse: _number(json['rmse'], 'metrics.rmse'),
      wape: _number(json['wape'], 'metrics.wape'),
    );
  }
}

class AiForecastPrediction {
  const AiForecastPrediction({
    required this.lineId,
    required this.targetStart,
    required this.horizonHours,
    required this.predictedPassengers,
    required this.congestionLevel,
    required this.confidence,
    required this.source,
    required this.isSynthetic,
    required this.notes,
  });

  final String lineId;
  final DateTime targetStart;
  final int horizonHours;
  final double predictedPassengers;
  final String congestionLevel;
  final double confidence;
  final String source;
  final bool isSynthetic;
  final String notes;

  factory AiForecastPrediction.fromJson(Object? value) {
    final json = _jsonObject(value, 'prediction');
    final targetStart = _requiredString(
      json['target_start'],
      'prediction.target_start',
    );
    final horizonHours = _integer(
      json['horizon_hours'],
      'prediction.horizon_hours',
    );
    final confidence = _number(
      json['confidence'],
      'prediction.confidence',
    );
    if (horizonHours < 1 || horizonHours > 6) {
      throw const FormatException(
        'prediction.horizon_hours must be between 1 and 6.',
      );
    }
    if (confidence < 0 || confidence > 1) {
      throw const FormatException(
        'prediction.confidence must be between 0 and 1.',
      );
    }
    final congestion = _requiredString(
      json['congestion_level'],
      'prediction.congestion_level',
    );
    if (!const {'low', 'medium', 'high'}.contains(congestion)) {
      throw const FormatException(
        'prediction.congestion_level must be low, medium, or high.',
      );
    }
    return AiForecastPrediction(
      lineId: _requiredString(json['line_id'], 'prediction.line_id'),
      targetStart: _dateTime(targetStart, 'prediction.target_start'),
      horizonHours: horizonHours,
      predictedPassengers: _number(
        json['predicted_passengers'],
        'prediction.predicted_passengers',
      ),
      congestionLevel: congestion,
      confidence: confidence,
      source: _requiredString(json['source'], 'prediction.source'),
      isSynthetic: _boolean(json['is_synthetic'], 'prediction.is_synthetic'),
      notes: _requiredString(json['notes'], 'prediction.notes'),
    );
  }
}

class AiForecastBatch {
  const AiForecastBatch({
    required this.schemaVersion,
    required this.forecastRunId,
    required this.model,
    required this.trainCutoff,
    required this.generatedAt,
    required this.metrics,
    required this.isSynthetic,
    required this.updateCadence,
    required this.timezone,
    required this.predictions,
  });

  final String schemaVersion;
  final String forecastRunId;
  final AiForecastModel model;
  final DateTime trainCutoff;
  final DateTime generatedAt;
  final AiForecastMetrics metrics;
  final bool isSynthetic;
  final String updateCadence;
  final String timezone;
  final List<AiForecastPrediction> predictions;

  AiForecastBatch withPredictions(List<AiForecastPrediction> value) =>
      AiForecastBatch(
        schemaVersion: schemaVersion,
        forecastRunId: forecastRunId,
        model: model,
        trainCutoff: trainCutoff,
        generatedAt: generatedAt,
        metrics: metrics,
        isSynthetic: isSynthetic,
        updateCadence: updateCadence,
        timezone: timezone,
        predictions: List.unmodifiable(value),
      );

  factory AiForecastBatch.fromJson(Object? value) {
    final json = _jsonObject(value, 'forecast batch');
    final rawPredictions = json['predictions'];
    if (rawPredictions is! List) {
      throw const FormatException('predictions must be a JSON array.');
    }
    return AiForecastBatch(
      schemaVersion: _requiredString(
        json['schema_version'],
        'schema_version',
      ),
      forecastRunId: _requiredString(
        json['forecast_run_id'],
        'forecast_run_id',
      ),
      model: AiForecastModel.fromJson(json['model']),
      trainCutoff: _dateTime(
        _requiredString(json['train_cutoff'], 'train_cutoff'),
        'train_cutoff',
      ),
      generatedAt: _dateTime(
        _requiredString(json['generated_at'], 'generated_at'),
        'generated_at',
      ),
      metrics: AiForecastMetrics.fromJson(json['metrics']),
      isSynthetic: _boolean(json['is_synthetic'], 'is_synthetic'),
      updateCadence: _requiredString(
        json['update_cadence'],
        'update_cadence',
      ),
      timezone: _requiredString(json['timezone'], 'timezone'),
      predictions: List.unmodifiable(
        rawPredictions.map(AiForecastPrediction.fromJson),
      ),
    );
  }
}

Map<String, dynamic> _jsonObject(Object? value, String field) {
  if (value is Map<String, dynamic>) return value;
  if (value is Map) {
    final result = <String, dynamic>{};
    for (final entry in value.entries) {
      if (entry.key is! String) {
        throw FormatException('$field must have string keys.');
      }
      result[entry.key as String] = entry.value;
    }
    return result;
  }
  throw FormatException('$field must be a JSON object.');
}

String _requiredString(Object? value, String field) {
  if (value is String && value.isNotEmpty) return value;
  throw FormatException('$field must be a non-empty string.');
}

double _number(Object? value, String field) {
  if (value is num && value.isFinite) return value.toDouble();
  throw FormatException('$field must be a finite number.');
}

int _integer(Object? value, String field) {
  if (value is int) return value;
  throw FormatException('$field must be an integer.');
}

bool _boolean(Object? value, String field) {
  if (value is bool) return value;
  throw FormatException('$field must be a boolean.');
}

DateTime _dateTime(String value, String field) {
  try {
    return DateTime.parse(value);
  } on FormatException {
    throw FormatException('$field must be an ISO 8601 timestamp.');
  }
}
