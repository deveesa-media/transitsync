import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../config/app_config.dart';

@immutable
class StationRatingSummary {
  const StationRatingSummary({
    required this.ratingCount,
    required this.averageRating,
    required this.latestRating,
    required this.latestIssue,
    required this.updatedAt,
    required this.status,
  });

  factory StationRatingSummary.fromJson(Map<String, dynamic> json) {
    final count = json['rating_count'];
    final average = json['average_rating'];
    final latest = json['latest_rating'];
    final issue = json['latest_issue'];
    final updatedAt = json['updated_at'];
    final status = json['status'];
    if (count is! int ||
        average is! num ||
        latest is! int ||
        (issue != null && issue is! String) ||
        updatedAt is! String ||
        DateTime.tryParse(updatedAt) == null ||
        !{'good', 'warning', 'bad'}.contains(status)) {
      throw const FormatException('Invalid station rating summary');
    }
    return StationRatingSummary(
      ratingCount: count,
      averageRating: average.toDouble(),
      latestRating: latest,
      latestIssue: issue as String?,
      updatedAt: DateTime.parse(updatedAt),
      status: status as String,
    );
  }

  final int ratingCount;
  final double averageRating;
  final int latestRating;
  final String? latestIssue;
  final DateTime updatedAt;
  final String status;

  bool get requiresAlert => latestRating <= 2 || status == 'bad';
}

class StationRatingService {
  StationRatingService({
    http.Client? client,
    String? baseUrl,
    this.timeout = const Duration(seconds: 15),
  }) : _client = client ?? http.Client(),
       _baseUri = Uri.parse(
         baseUrl ??
             (AppConfig.apiBaseUrl.isEmpty
                 ? AppConfig.tripsApiBaseUrl
                 : AppConfig.apiBaseUrl),
       );

  final http.Client _client;
  final Uri _baseUri;
  final Duration timeout;

  Future<Map<String, StationRatingSummary>> getStationRatings() async {
    final uri = _baseUri.resolve('/api/ratings/stations');
    final http.Response response;
    try {
      response = await _client
          .get(uri, headers: const {'Accept': 'application/json'})
          .timeout(timeout);
    } on TimeoutException catch (error, stackTrace) {
      debugPrint('Station ratings request timed out: $error\n$stackTrace');
      rethrow;
    } on SocketException catch (error, stackTrace) {
      debugPrint('Station ratings API is unreachable: $error\n$stackTrace');
      rethrow;
    } on http.ClientException catch (error, stackTrace) {
      debugPrint('Station ratings request failed: $error\n$stackTrace');
      rethrow;
    }
    if (response.statusCode != 200) {
      throw HttpException(
        'Station ratings API returned ${response.statusCode}',
        uri: uri,
      );
    }
    final decoded = jsonDecode(utf8.decode(response.bodyBytes));
    if (decoded is! Map<String, dynamic> ||
        decoded['stations'] is! Map<String, dynamic>) {
      throw const FormatException('Invalid station ratings response');
    }
    return (decoded['stations'] as Map<String, dynamic>).map((id, summary) {
      if (summary is! Map<String, dynamic>) {
        throw const FormatException('Invalid station rating entry');
      }
      return MapEntry(id, StationRatingSummary.fromJson(summary));
    });
  }
}
