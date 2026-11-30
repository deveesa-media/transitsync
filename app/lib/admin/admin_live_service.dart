import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:web_socket_channel/web_socket_channel.dart';

import '../core/config/app_config.dart';

class AdminLiveEvent {
  const AdminLiveEvent({
    required this.id,
    required this.eventType,
    required this.resource,
    required this.occurredAt,
    this.resourceId,
    this.isLive = false,
  });

  factory AdminLiveEvent.fromJson(Map<String, dynamic> json) {
    final occurredAt = json['occurred_at'];
    if (json['id'] is! int ||
        json['event_type'] is! String ||
        json['resource'] is! String ||
        (json['resource_id'] != null && json['resource_id'] is! String) ||
        occurredAt is! String ||
        DateTime.tryParse(occurredAt) == null) {
      throw const FormatException('Invalid admin event.');
    }
    return AdminLiveEvent(
      id: json['id'] as int,
      eventType: json['event_type'] as String,
      resource: json['resource'] as String,
      resourceId: json['resource_id'] as String?,
      occurredAt: DateTime.parse(occurredAt),
    );
  }

  final int id;
  final String eventType;
  final String resource;
  final String? resourceId;
  final DateTime occurredAt;
  final bool isLive;

  AdminLiveEvent asLive() => AdminLiveEvent(
    id: id,
    eventType: eventType,
    resource: resource,
    resourceId: resourceId,
    occurredAt: occurredAt,
    isLive: true,
  );
}

class AdminAiReport {
  const AdminAiReport({
    required this.id,
    required this.reportType,
    required this.fromCode,
    required this.toCode,
    required this.delayMinutes,
    required this.reportedAt,
    this.note,
  });

  factory AdminAiReport.fromJson(Map<String, dynamic> json) {
    final reportedAt = json['reported_at'];
    if (json['id'] is! String ||
        json['report_type'] is! String ||
        json['from_code'] is! String ||
        json['to_code'] is! String ||
        json['delay_minutes'] is! int ||
        (json['note'] != null && json['note'] is! String) ||
        reportedAt is! String ||
        DateTime.tryParse(reportedAt) == null) {
      throw const FormatException('Invalid AI report.');
    }
    return AdminAiReport(
      id: json['id'] as String,
      reportType: json['report_type'] as String,
      fromCode: json['from_code'] as String,
      toCode: json['to_code'] as String,
      delayMinutes: json['delay_minutes'] as int,
      note: json['note'] as String?,
      reportedAt: DateTime.parse(reportedAt),
    );
  }

  final String id;
  final String reportType;
  final String fromCode;
  final String toCode;
  final int delayMinutes;
  final String? note;
  final DateTime reportedAt;
}

class AdminApiException implements Exception {
  const AdminApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

class AdminLiveService {
  AdminLiveService({required http.Client httpClient})
    : _client = httpClient,
      _baseUri = Uri.parse(
        AppConfig.apiBaseUrl.isEmpty
            ? AppConfig.tripsApiBaseUrl
            : AppConfig.apiBaseUrl,
      );

  final http.Client _client;
  final Uri _baseUri;

  Future<List<AdminAiReport>> getAiReports(String token) async {
    final uri = _baseUri.resolve('/api/admin/ai/reports?limit=50');
    final response = await _client
        .get(uri, headers: _headers(token))
        .timeout(const Duration(seconds: 10));
    if (response.statusCode != 200) {
      throw AdminApiException(
        'AI reports API returned HTTP ${response.statusCode}.',
        statusCode: response.statusCode,
      );
    }
    final decoded = jsonDecode(utf8.decode(response.bodyBytes));
    if (decoded is! Map<String, dynamic> || decoded['reports'] is! List) {
      throw const FormatException('Invalid admin AI reports response.');
    }
    return (decoded['reports'] as List)
        .map((item) {
          if (item is! Map<String, dynamic>) {
            throw const FormatException('Invalid admin AI report record.');
          }
          return AdminAiReport.fromJson(item);
        })
        .toList(growable: false);
  }

  Stream<List<AdminLiveEvent>> watchEvents(String token) async* {
    final endpoint = _baseUri.resolve('/api/admin/events/ws');
    final socketUri = endpoint.replace(
      scheme: endpoint.scheme == 'https' ? 'wss' : 'ws',
    );
    final channel = WebSocketChannel.connect(
      socketUri,
      protocols: ['transitsync-admin', token],
    );
    try {
      await channel.ready.timeout(const Duration(seconds: 10));
      var events = await _getEvents(token);
      yield events;
      await for (final message in channel.stream) {
        final decoded = jsonDecode(message as String);
        if (decoded is! Map<String, dynamic>) {
          throw const FormatException('Invalid live admin event.');
        }
        final event = AdminLiveEvent.fromJson(decoded).asLive();
        events = _mergeEvents(events, [event]);
        yield events;
      }
      throw const AdminApiException('Admin live connection closed.');
    } finally {
      unawaited(channel.sink.close());
    }
  }

  Future<List<AdminLiveEvent>> _getEvents(String token) async {
    final uri = _baseUri.resolve('/api/admin/events?limit=50&after_id=0');
    final response = await _client
        .get(uri, headers: _headers(token))
        .timeout(const Duration(seconds: 10));
    if (response.statusCode != 200) {
      throw AdminApiException(
        'Admin events API returned HTTP ${response.statusCode}.',
        statusCode: response.statusCode,
      );
    }
    final decoded = jsonDecode(utf8.decode(response.bodyBytes));
    if (decoded is! Map<String, dynamic> || decoded['events'] is! List) {
      throw const FormatException('Invalid admin events response.');
    }
    final events = (decoded['events'] as List)
        .map((item) {
          if (item is! Map<String, dynamic>) {
            throw const FormatException('Invalid admin event record.');
          }
          return AdminLiveEvent.fromJson(item);
        })
        .toList(growable: false);
    return _mergeEvents(const [], events);
  }

  Map<String, String> _headers(String token) => {
    'Accept': 'application/json',
    'Authorization': 'Bearer $token',
  };

  List<AdminLiveEvent> _mergeEvents(
    List<AdminLiveEvent> current,
    List<AdminLiveEvent> incoming,
  ) {
    final byId = {for (final event in current) event.id: event};
    for (final event in incoming) {
      byId[event.id] = event;
    }
    final merged = byId.values.toList()
      ..sort((first, second) => second.id.compareTo(first.id));
    return merged.take(50).toList(growable: false);
  }
}
