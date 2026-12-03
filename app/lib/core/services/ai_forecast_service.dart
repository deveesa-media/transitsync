import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/ai_forecast.dart';

const forecastLineIds = [
  'line_magha_minya_01',
  'line_shara_kheima_ateeb_01',
  'line_dahlau_market_01',
];

class AiForecastService {
  AiForecastService({
    required String baseUrl,
    required this._client,
  }) : _baseUrl = baseUrl.trim();

  final String _baseUrl;
  final http.Client _client;

  Future<AiForecastBatch> fetchLatestBatch() async {
    if (_baseUrl.isEmpty) {
      throw StateError('Forecast API URL is not configured.');
    }
    final batches = await Future.wait(
      forecastLineIds.map(_fetchLatestForLine),
    );
    final first = batches.first;
    if (batches.any(
      (batch) => batch.forecastRunId != first.forecastRunId,
    )) {
      throw const FormatException(
        'Latest forecasts do not belong to one consistent forecast run.',
      );
    }
    final predictions = batches
        .expand((batch) => batch.predictions)
        .toList()
      ..sort((a, b) {
        final lineOrder = forecastLineIds
            .indexOf(a.lineId)
            .compareTo(forecastLineIds.indexOf(b.lineId));
        return lineOrder != 0
            ? lineOrder
            : a.horizonHours.compareTo(b.horizonHours);
      });
    if (predictions.isEmpty) {
      throw const FormatException('The API returned no forecast predictions.');
    }
    return first.withPredictions(predictions);
  }

  Future<AiForecastBatch> _fetchLatestForLine(String lineId) async {
    final root = _baseUrl.endsWith('/')
        ? _baseUrl.substring(0, _baseUrl.length - 1)
        : _baseUrl;
    final endpoint = Uri.parse('$root/api/forecasts/latest').replace(
      queryParameters: {'line_id': lineId},
    );
    final response = await _client
        .get(endpoint, headers: const {'Accept': 'application/json'})
        .timeout(const Duration(seconds: 15));
    if (response.statusCode != 200) {
      final detail = utf8.decode(response.bodyBytes);
      throw AiForecastApiException(
        statusCode: response.statusCode,
        message: detail.isEmpty ? 'Forecast API request failed.' : detail,
      );
    }
    try {
      return AiForecastBatch.fromJson(jsonDecode(utf8.decode(response.bodyBytes)));
    } on FormatException catch (error) {
      throw AiForecastApiException(
        statusCode: response.statusCode,
        message: 'Forecast API response is invalid: ${error.message}',
      );
    }
  }
}

class AiForecastApiException implements Exception {
  const AiForecastApiException({
    required this.statusCode,
    required this.message,
  });

  final int statusCode;
  final String message;

  @override
  String toString() => 'AiForecastApiException($statusCode): $message';
}
