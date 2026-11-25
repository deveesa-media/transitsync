import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/ai_results.dart';

class AiResultsRepository {
  AiResultsRepository({AssetBundle? bundle}) : _bundle = bundle ?? rootBundle;

  static const metricsPath = 'assets/data/ai_metrics.json';
  static const modelComparisonPath = 'assets/data/model_comparison.csv';
  static const peakHoursPath = 'assets/data/peak_hours_by_route.csv';
  static const routeRankingPath = 'assets/data/route_ranking.csv';
  static const sourceConfigPath = 'assets/data/source_config.json';

  final AssetBundle _bundle;

  Future<AiResultsBundle> loadResults() async {
    final metrics = AiMetrics.fromJson(
      jsonDecode(await _bundle.loadString(metricsPath)) as Map<String, dynamic>,
    );
    final comparison = parseCsvRecords(
      await _bundle.loadString(modelComparisonPath),
    ).map(ModelComparisonRow.fromCsv).toList();
    final peaks = parseCsvRecords(
      await _bundle.loadString(peakHoursPath),
    ).map(PeakHourRow.fromCsv).toList();
    final rankings = parseCsvRecords(
      await _bundle.loadString(routeRankingPath),
    ).map(RouteRankingRow.fromCsv).toList();
    return AiResultsBundle(
      metrics: metrics,
      modelComparison: comparison,
      peakHours: peaks,
      routeRanking: rankings,
    );
  }

  Future<SourceConfiguration> loadSourceConfiguration() async {
    final decoded = jsonDecode(
      await _bundle.loadString(sourceConfigPath),
    );
    return SourceConfiguration.fromJson(decoded as Map<String, dynamic>);
  }
}

List<Map<String, String>> parseCsvRecords(String contents) {
  final rows = _parseCsv(contents);
  if (rows.isEmpty) throw const FormatException('CSV has no header row');
  final headers = rows.first;
  if (headers.any((header) => header.isEmpty) ||
      headers.toSet().length != headers.length) {
    throw const FormatException('CSV header contains empty or duplicate names');
  }
  return rows.skip(1).where((row) => row.any((field) => field.isNotEmpty)).map((
    row,
  ) {
    if (row.length != headers.length) {
      throw const FormatException('CSV row does not match the header shape');
    }
    return Map<String, String>.fromIterables(headers, row);
  }).toList();
}

List<List<String>> _parseCsv(String contents) {
  final rows = <List<String>>[];
  var row = <String>[];
  final field = StringBuffer();
  var quoted = false;
  for (var index = 0; index < contents.length; index++) {
    final character = contents[index];
    if (quoted) {
      if (character == '"' &&
          index + 1 < contents.length &&
          contents[index + 1] == '"') {
        field.write('"');
        index++;
      } else if (character == '"') {
        quoted = false;
      } else {
        field.write(character);
      }
      continue;
    }
    if (character == '"' && field.isEmpty) {
      quoted = true;
    } else if (character == ',') {
      row.add(field.toString());
      field.clear();
    } else if (character == '\n' || character == '\r') {
      row.add(field.toString());
      field.clear();
      if (row.any((value) => value.isNotEmpty)) rows.add(row);
      row = [];
      if (character == '\r' &&
          index + 1 < contents.length &&
          contents[index + 1] == '\n') {
        index++;
      }
    } else {
      field.write(character);
    }
  }
  if (quoted) throw const FormatException('CSV has an unclosed quoted field');
  if (field.isNotEmpty || row.isNotEmpty) {
    row.add(field.toString());
    if (row.any((value) => value.isNotEmpty)) rows.add(row);
  }
  return rows;
}
