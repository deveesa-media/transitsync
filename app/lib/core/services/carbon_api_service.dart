import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../config/app_config.dart';

@immutable
class CarbonImpactSummary {
  const CarbonImpactSummary({
    required this.journeyCount,
    required this.co2SavedKg,
    required this.distanceKm,
    required this.tripIds,
  });

  factory CarbonImpactSummary.fromJson(Map<String, dynamic> json) {
    final journeyCount = json['journey_count'];
    final co2Saved = json['total_co2_saved_kg'];
    final distance = json['total_distance_km'];
    final tripIds = json['trip_ids'];
    if (journeyCount is! int ||
        (co2Saved != null && co2Saved is! num) ||
        (distance != null && distance is! num) ||
        tripIds is! List ||
        tripIds.any((id) => id is! String)) {
      throw const FormatException('Invalid carbon summary response');
    }
    return CarbonImpactSummary(
      journeyCount: journeyCount,
      co2SavedKg: (co2Saved as num?)?.toDouble(),
      distanceKm: (distance as num?)?.toDouble(),
      tripIds: tripIds.cast<String>().toSet(),
    );
  }

  final int journeyCount;
  final double? co2SavedKg;
  final double? distanceKm;
  final Set<String> tripIds;

  bool get hasData =>
      journeyCount > 0 && co2SavedKg != null && distanceKm != null;
}

class CarbonApiException implements Exception {
  const CarbonApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

class CarbonApiService {
  CarbonApiService(
    this._preferences, {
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

  static const _userIdKey = 'transitsync.carbon_user_id.v1';
  final SharedPreferences _preferences;
  final http.Client _client;
  final Uri _baseUri;
  final Duration timeout;
  Future<String>? _userIdFuture;

  Future<String> getOrCreateUserId() async {
    final active = _userIdFuture;
    if (active != null) return active;
    final pending = _loadOrCreateUserId();
    _userIdFuture = pending;
    try {
      return await pending;
    } on Object {
      if (identical(_userIdFuture, pending)) _userIdFuture = null;
      rethrow;
    }
  }

  Future<String> _loadOrCreateUserId() async {
    final existing = _preferences.getString(_userIdKey);
    if (existing != null && existing.isNotEmpty) return existing;
    final userId = 'device_${DateTime.now().microsecondsSinceEpoch}';
    if (!await _preferences.setString(_userIdKey, userId)) {
      throw StateError('Could not save the carbon user ID');
    }
    return userId;
  }

  Future<CarbonImpactSummary> getPersonalSummary() async {
    final userId = await getOrCreateUserId();
    return _getSummary(userId: userId);
  }

  Future<CarbonImpactSummary> getCommunitySummary() => _getSummary();

  Future<bool> recordJourney({
    required String tripId,
    required String fromCode,
    required String toCode,
    required String mode,
    required double distanceKm,
  }) async {
    if (tripId.trim().isEmpty ||
        fromCode.trim().isEmpty ||
        toCode.trim().isEmpty ||
        mode.trim().isEmpty ||
        !distanceKm.isFinite ||
        distanceKm <= 0) {
      throw ArgumentError('A valid journey and positive distance are required');
    }
    final userId = await getOrCreateUserId();
    final journeyId = '$userId:$tripId';
    if (journeyId.length > 240) {
      throw ArgumentError.value(tripId, 'tripId', 'is too long to store');
    }
    final response = await _request(
      () => _client
          .post(
            _baseUri.resolve('/api/carbon/journeys'),
            headers: const {
              'Accept': 'application/json',
              'Content-Type': 'application/json',
            },
            body: jsonEncode({
              'journey_id': journeyId,
              'trip_id': tripId,
              'user_id': userId,
              'from_code': fromCode,
              'to_code': toCode,
              'mode': mode,
              'distance_km': distanceKm,
            }),
          )
          .timeout(timeout),
    );
    if (response.statusCode != 201) {
      throw CarbonApiException(
        'Carbon API returned ${response.statusCode}: ${response.body}',
      );
    }
    final decoded = jsonDecode(utf8.decode(response.bodyBytes));
    if (decoded is! Map<String, dynamic> ||
        !{'stored', 'already_stored'}.contains(decoded['status'])) {
      throw const FormatException('Invalid carbon journey response');
    }
    return decoded['status'] == 'stored';
  }

  Future<CarbonImpactSummary> _getSummary({String? userId}) async {
    final uri = _baseUri
        .resolve('/api/carbon/summary')
        .replace(queryParameters: userId == null ? null : {'user_id': userId});
    final response = await _request(
      () => _client
          .get(uri, headers: const {'Accept': 'application/json'})
          .timeout(timeout),
    );
    if (response.statusCode != 200) {
      throw CarbonApiException(
        'Carbon summary API returned ${response.statusCode}: ${response.body}',
      );
    }
    final decoded = jsonDecode(utf8.decode(response.bodyBytes));
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Invalid carbon summary response');
    }
    return CarbonImpactSummary.fromJson(decoded);
  }

  Future<http.Response> _request(
    Future<http.Response> Function() request,
  ) async {
    try {
      return await request();
    } on TimeoutException catch (error, stackTrace) {
      debugPrint('Carbon API request timed out: $error\n$stackTrace');
      throw const CarbonApiException('Carbon API request timed out');
    } on SocketException catch (error, stackTrace) {
      debugPrint('Carbon API is unreachable: $error\n$stackTrace');
      throw const CarbonApiException('Carbon API is unavailable offline');
    } on http.ClientException catch (error, stackTrace) {
      debugPrint('Carbon API request failed: $error\n$stackTrace');
      throw const CarbonApiException('Carbon API request failed');
    }
  }
}
