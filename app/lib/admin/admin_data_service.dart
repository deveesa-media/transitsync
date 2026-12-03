import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config.dart';

class AdminDataException implements Exception {
  const AdminDataException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

class AdminFare {
  const AdminFare({
    required this.id,
    required this.mode,
    required this.minStations,
    required this.maxStations,
    required this.priceEgp,
    required this.source,
    required this.updatedAt,
  });

  factory AdminFare.fromJson(Map<String, dynamic> json) {
    final updatedAt = json['updated_at'];
    if (json['id'] is! String ||
        json['mode'] is! String ||
        json['min_stations'] is! int ||
        json['max_stations'] is! int ||
        json['price_egp'] is! num ||
        json['source'] is! String ||
        updatedAt is! String ||
        DateTime.tryParse(updatedAt) == null) {
      throw const FormatException('Invalid fare record from admin API.');
    }
    return AdminFare(
      id: json['id'] as String,
      mode: json['mode'] as String,
      minStations: json['min_stations'] as int,
      maxStations: json['max_stations'] as int,
      priceEgp: (json['price_egp'] as num).toDouble(),
      source: json['source'] as String,
      updatedAt: DateTime.parse(updatedAt),
    );
  }

  final String id;
  final String mode;
  final int minStations;
  final int maxStations;
  final double priceEgp;
  final String source;
  final DateTime updatedAt;

  Map<String, Object> toJson() => {
    'mode': mode,
    'min_stations': minStations,
    'max_stations': maxStations,
    'price_egp': priceEgp,
    'source': source,
  };
}

class AdminSchedule {
  const AdminSchedule({
    required this.id,
    required this.mode,
    required this.line,
    required this.firstTrip,
    required this.lastTrip,
    required this.frequencyPeakMin,
    required this.frequencyOffpeakMin,
    required this.notes,
    required this.updatedAt,
  });

  factory AdminSchedule.fromJson(Map<String, dynamic> json) {
    final updatedAt = json['updated_at'];
    if (json['id'] is! String ||
        json['mode'] is! String ||
        json['line'] is! String ||
        json['first_trip'] is! String ||
        json['last_trip'] is! String ||
        json['frequency_peak_min'] is! int ||
        json['frequency_offpeak_min'] is! int ||
        json['notes'] is! String ||
        updatedAt is! String ||
        DateTime.tryParse(updatedAt) == null) {
      throw const FormatException('Invalid schedule record from admin API.');
    }
    return AdminSchedule(
      id: json['id'] as String,
      mode: json['mode'] as String,
      line: json['line'] as String,
      firstTrip: json['first_trip'] as String,
      lastTrip: json['last_trip'] as String,
      frequencyPeakMin: json['frequency_peak_min'] as int,
      frequencyOffpeakMin: json['frequency_offpeak_min'] as int,
      notes: json['notes'] as String,
      updatedAt: DateTime.parse(updatedAt),
    );
  }

  final String id;
  final String mode;
  final String line;
  final String firstTrip;
  final String lastTrip;
  final int frequencyPeakMin;
  final int frequencyOffpeakMin;
  final String notes;
  final DateTime updatedAt;

  Map<String, Object> toJson() => {
    'mode': mode,
    'line': line,
    'first_trip': firstTrip,
    'last_trip': lastTrip,
    'frequency_peak_min': frequencyPeakMin,
    'frequency_offpeak_min': frequencyOffpeakMin,
    'notes': notes,
  };
}

class AdminStation {
  const AdminStation({
    required this.id,
    required this.arabicName,
    required this.englishName,
    required this.city,
    required this.governorate,
    required this.modes,
    required this.isActive,
    required this.line,
    required this.isTransfer,
    required this.stationOrder,
    required this.arrivalTime,
    required this.departureTime,
    required this.lineSchedules,
  });

  factory AdminStation.fromJson(Map<String, dynamic> json) {
    final modes = json['modes'];
    final rawLineSchedules = json['line_schedules'];
    if (json['id'] is! String ||
        json['arabic_name'] is! String ||
        json['english_name'] is! String ||
        json['city'] is! String ||
        json['governorate'] is! String ||
        modes is! List ||
        modes.any((mode) => mode is! String) ||
        json['is_active'] is! bool ||
        (json['line'] != null && json['line'] is! String) ||
        json['is_transfer'] is! bool ||
        (json['station_order'] != null && json['station_order'] is! int) ||
        (json['arrival_time'] != null && json['arrival_time'] is! String) ||
        (json['departure_time'] != null && json['departure_time'] is! String) ||
        (rawLineSchedules != null &&
            (rawLineSchedules is! List ||
                rawLineSchedules.any(
                  (entry) =>
                      entry is! Map<String, dynamic> ||
                      entry['line'] is! String ||
                      entry['station_order'] is! int ||
                      entry['arrival_time'] is! String ||
                      entry['departure_time'] is! String ||
                      entry['train_number'] is! String,
                )))) {
      throw const FormatException('Invalid station record from admin API.');
    }
    return AdminStation(
      id: json['id'] as String,
      arabicName: json['arabic_name'] as String,
      englishName: json['english_name'] as String,
      city: json['city'] as String,
      governorate: json['governorate'] as String,
      modes: modes.cast<String>(),
      isActive: json['is_active'] as bool,
      line: json['line'] as String?,
      isTransfer: json['is_transfer'] as bool,
      stationOrder: json['station_order'] as int?,
      arrivalTime: json['arrival_time'] as String?,
      departureTime: json['departure_time'] as String?,
      lineSchedules: [
        for (final entry in (rawLineSchedules as List? ?? const []))
          AdminStationLineSchedule.fromJson(
            Map<String, dynamic>.from(entry as Map),
          ),
      ],
    );
  }

  final String id;
  final String arabicName;
  final String englishName;
  final String city;
  final String governorate;
  final List<String> modes;
  final bool isActive;
  final String? line;
  final bool isTransfer;
  final int? stationOrder;
  final String? arrivalTime;
  final String? departureTime;
  final List<AdminStationLineSchedule> lineSchedules;

  Map<String, Object?> toUpdateJson({
    required String arabicName,
    required String englishName,
    required String line,
    required bool isTransfer,
  }) => {
    'arabic_name': arabicName,
    'english_name': englishName,
    'city': city,
    'governorate': governorate,
    'modes': modes,
    'is_active': isActive,
    'line': line,
    'is_transfer': isTransfer,
    'station_order': stationOrder,
    'arrival_time': arrivalTime,
    'departure_time': departureTime,
    'line_schedules': [
      for (final schedule in lineSchedules) schedule.toJson(),
    ],
  };
}

class AdminStationLineSchedule {
  const AdminStationLineSchedule({
    required this.line,
    required this.stationOrder,
    required this.arrivalTime,
    required this.departureTime,
    required this.trainNumber,
  });

  factory AdminStationLineSchedule.fromJson(Map<String, dynamic> json) =>
      AdminStationLineSchedule(
        line: json['line'] as String,
        stationOrder: json['station_order'] as int,
        arrivalTime: json['arrival_time'] as String,
        departureTime: json['departure_time'] as String,
        trainNumber: json['train_number'] as String,
      );

  final String line;
  final int stationOrder;
  final String arrivalTime;
  final String departureTime;
  final String trainNumber;

  Map<String, Object> toJson() => {
    'line': line,
    'station_order': stationOrder,
    'arrival_time': arrivalTime,
    'departure_time': departureTime,
    'train_number': trainNumber,
  };
}

class AdminDataService {
  AdminDataService({required http.Client client, String? baseUrl})
    : _httpClient = client,
      _baseUri = Uri.parse(baseUrl ?? getBaseUrl());

  final http.Client _httpClient;
  final Uri _baseUri;

  Future<List<AdminFare>> getFares(String token) =>
      _getItems('/api/fares', token, AdminFare.fromJson);

  Future<AdminFare> createFare(String token, Map<String, Object> fare) async =>
      AdminFare.fromJson(
        await _send(
          '/api/admin/fares',
          token,
          method: 'POST',
          body: fare,
          acceptedStatuses: const {200, 201},
        ),
      );

  Future<AdminFare> updateFare(
    String token,
    String id,
    Map<String, Object> fare,
  ) async => AdminFare.fromJson(
    await _send(
      '/api/admin/fares/${Uri.encodeComponent(id)}',
      token,
      method: 'PUT',
      body: fare,
    ),
  );

  Future<void> deleteFare(String token, String id) async {
    await _send(
      '/api/admin/fares/${Uri.encodeComponent(id)}',
      token,
      method: 'DELETE',
      acceptedStatuses: const {204},
    );
  }

  Future<List<AdminSchedule>> getSchedules(String token) =>
      _getItems('/api/schedules', token, AdminSchedule.fromJson);

  Future<AdminSchedule> createSchedule(
    String token,
    Map<String, Object> schedule,
  ) async => AdminSchedule.fromJson(
    await _send(
      '/api/admin/schedules',
      token,
      method: 'POST',
      body: schedule,
      acceptedStatuses: const {200, 201},
    ),
  );

  Future<AdminSchedule> updateSchedule(
    String token,
    String id,
    Map<String, Object> schedule,
  ) async => AdminSchedule.fromJson(
    await _send(
      '/api/admin/schedules/${Uri.encodeComponent(id)}',
      token,
      method: 'PUT',
      body: schedule,
    ),
  );

  Future<void> deleteSchedule(String token, String id) async {
    await _send(
      '/api/admin/schedules/${Uri.encodeComponent(id)}',
      token,
      method: 'DELETE',
      acceptedStatuses: const {204},
    );
  }

  Future<List<AdminStation>> getStations(String token) =>
      _getItems('/api/admin/stations', token, AdminStation.fromJson);

  Future<AdminStation> updateStation(
    String token,
    AdminStation station, {
    required String arabicName,
    required String englishName,
    required String line,
    required bool isTransfer,
  }) async => AdminStation.fromJson(
    await _send(
      '/api/admin/stations/${Uri.encodeComponent(station.id)}',
      token,
      method: 'PUT',
      body: station.toUpdateJson(
        arabicName: arabicName,
        englishName: englishName,
        line: line,
        isTransfer: isTransfer,
      ),
    ),
  );

  Future<List<T>> _getItems<T>(
    String path,
    String token,
    T Function(Map<String, dynamic>) parse,
  ) async {
    final response = await _send(path, token);
    final items = response['items'];
    if (items is! List) {
      throw const FormatException('Invalid items list from admin API.');
    }
    return items
        .map((item) {
          if (item is! Map<String, dynamic>) {
            throw const FormatException('Invalid item from admin API.');
          }
          return parse(item);
        })
        .toList(growable: false);
  }

  Future<Map<String, dynamic>> _send(
    String path,
    String token, {
    String method = 'GET',
    Map<String, Object?>? body,
    Set<int> acceptedStatuses = const {200},
  }) async {
    final uri = _baseUri.resolve(path);
    final headers = <String, String>{
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
      if (body != null) 'Content-Type': 'application/json',
    };
    final http.Response response;
    try {
      response = switch (method) {
        'GET' =>
          await _httpClient
              .get(uri, headers: headers)
              .timeout(const Duration(seconds: 15)),
        'POST' =>
          await _httpClient
              .post(uri, headers: headers, body: jsonEncode(body))
              .timeout(const Duration(seconds: 15)),
        'PUT' =>
          await _httpClient
              .put(uri, headers: headers, body: jsonEncode(body))
              .timeout(const Duration(seconds: 15)),
        'DELETE' =>
          await _httpClient
              .delete(uri, headers: headers)
              .timeout(const Duration(seconds: 15)),
        _ => throw ArgumentError.value(method, 'method'),
      };
    } on TimeoutException {
      throw const AdminDataException('Admin API request timed out.');
    } on http.ClientException catch (error) {
      throw AdminDataException('Could not reach the admin API: $error');
    }
    if (!acceptedStatuses.contains(response.statusCode)) {
      var detail = utf8.decode(response.bodyBytes);
      try {
        final decoded = jsonDecode(detail);
        if (decoded is Map<String, dynamic> && decoded['detail'] is String) {
          detail = decoded['detail'] as String;
        }
      } on FormatException {
        // Keep the response body as the explicit error detail.
      }
      throw AdminDataException(
        'Admin API returned HTTP ${response.statusCode}: $detail',
        statusCode: response.statusCode,
      );
    }
    if (response.statusCode == 204 || response.bodyBytes.isEmpty) {
      return const {};
    }
    final decoded = jsonDecode(utf8.decode(response.bodyBytes));
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Invalid response from admin API.');
    }
    return decoded;
  }
}
