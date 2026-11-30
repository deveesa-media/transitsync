import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../config/app_config.dart';
import '../models/backend_trip.dart';
import '../models/trip.dart';
import 'api_service.dart';

class TripsApiService {
  TripsApiService({
    http.Client? client,
    String? baseUrl,
    this.preferences,
    this.onCacheWritten,
    this._timeout = const Duration(seconds: 20),
  }) : _client = client ?? http.Client(),
       _baseUri = Uri.parse(
         baseUrl ??
             (AppConfig.apiBaseUrl.isEmpty
                 ? AppConfig.tripsApiBaseUrl
                 : AppConfig.apiBaseUrl),
       );

  final http.Client _client;
  final SharedPreferences? preferences;
  final Future<void> Function()? onCacheWritten;
  final Uri _baseUri;
  final Duration _timeout;
  static const _cacheKey = 'transitsync.schedule_cache.v1';

  static const _stationCodes = {
    'ramses': 'M1-Shohadaa',
    'eg-metro-ramses': 'M1-Shohadaa',
    'osm-node-3605745439': 'ENR-SIDI-GABER',
  };

  Future<List<BackendTrip>> getTrips(TripQuery query) async {
    final fromCode = _stationCodes[query.fromId] ?? query.fromId;
    final toCode = _stationCodes[query.toId] ?? query.toId;
    final uri = _baseUri
        .resolve('/trips')
        .replace(queryParameters: {'from_code': fromCode, 'to_code': toCode});

    final http.Response response;
    try {
      response = await _client
          .get(uri, headers: const {'Accept': 'application/json'})
          .timeout(_timeout);
    } on TimeoutException catch (error, stackTrace) {
      debugPrint(
        'GET $uri timed out after ${_timeout.inSeconds}s: $error\n$stackTrace',
      );
      final cached = await _readCachedTrips(fromCode, toCode);
      if (cached != null) return cached;
      throw const ApiException('The trips server took too long to answer');
    } on SocketException catch (error, stackTrace) {
      debugPrint('GET $uri could not reach the server: $error\n$stackTrace');
      final cached = await _readCachedTrips(fromCode, toCode);
      if (cached != null) return cached;
      throw const ApiException('Could not reach the trips server');
    } on http.ClientException catch (error, stackTrace) {
      debugPrint('GET $uri failed: $error\n$stackTrace');
      final cached = await _readCachedTrips(fromCode, toCode);
      if (cached != null) return cached;
      throw const ApiException('The trips request failed');
    }

    if (response.statusCode != 200) {
      debugPrint(
        'GET $uri returned HTTP ${response.statusCode}: ${response.body}',
      );
      final error = ApiException(
        'Unexpected answer from the trips server',
        statusCode: response.statusCode,
      );
      if (response.statusCode >= 500) {
        final cached = await _readCachedTrips(fromCode, toCode);
        if (cached != null) return cached;
      }
      throw error;
    }

    final body = utf8.decode(response.bodyBytes);
    final decoded = jsonDecode(body);
    if (decoded is! List) {
      throw const FormatException('trips: expected a JSON list');
    }

    final trips = decoded
        .map((item) {
          if (item is! Map<String, dynamic>) {
            throw const FormatException('trips: each item must be an object');
          }
          return BackendTrip.fromJson(item);
        })
        .toList(growable: false);
    await _writeCachedTrips(fromCode, toCode, body);
    return trips;
  }

  Future<List<BackendTrip>?> _readCachedTrips(
    String fromCode,
    String toCode,
  ) async {
    final raw = preferences?.getString(_cacheKey);
    if (raw == null) return null;
    final decoded = jsonDecode(raw);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('schedule cache must be an object');
    }
    final entry = decoded[_routeKey(fromCode, toCode)];
    if (entry == null) return null;
    if (entry is! Map<String, dynamic> || entry['trips'] is! List) {
      throw const FormatException('schedule cache entry is invalid');
    }
    return (entry['trips'] as List)
        .map((item) {
          if (item is! Map<String, dynamic>) {
            throw const FormatException('cached trip must be an object');
          }
          return BackendTrip.fromJson(item);
        })
        .toList(growable: false);
  }

  Future<void> _writeCachedTrips(
    String fromCode,
    String toCode,
    String responseBody,
  ) async {
    final store = preferences;
    if (store == null) return;
    final existing = store.getString(_cacheKey);
    final cache = existing == null
        ? <String, dynamic>{}
        : jsonDecode(existing) as Map<String, dynamic>;
    cache[_routeKey(fromCode, toCode)] = {
      'updatedAt': DateTime.now().toUtc().toIso8601String(),
      'trips': jsonDecode(responseBody),
    };
    final orderedKeys = cache.keys.toList()
      ..sort((first, second) {
        final firstDate = DateTime.tryParse(
          (cache[first] as Map<String, dynamic>)['updatedAt'] as String,
        );
        final secondDate = DateTime.tryParse(
          (cache[second] as Map<String, dynamic>)['updatedAt'] as String,
        );
        return (secondDate ?? DateTime.fromMillisecondsSinceEpoch(0)).compareTo(
          firstDate ?? DateTime.fromMillisecondsSinceEpoch(0),
        );
      });
    for (final key in orderedKeys.skip(30)) {
      cache.remove(key);
    }
    if (!await store.setString(_cacheKey, jsonEncode(cache))) {
      throw StateError('Could not cache the transit schedule');
    }
    await onCacheWritten?.call();
  }

  String _routeKey(String fromCode, String toCode) =>
      jsonEncode([fromCode, toCode]);
}
