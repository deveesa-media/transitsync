import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

import '../config.dart';
import '../core/models/transit_data.dart';
import '../core/services/location_service.dart';
import '../core/services/nearest_station_service.dart';
import '../core/services/station_service.dart';
import '../core/utils/arabic_normalize.dart';
import 'transit_assistant_nlu.dart';

enum AssistantReplyKind {
  needRoute,
  singlePlace,
  currentPlaceNeedsDestination,
  needDestination,
  clarifyFareOrTime,
  nearestLocationRequired,
  nearestStation,
  nearestUnavailable,
  lineStatusUnavailable,
}

class AiConversationMessage {
  const AiConversationMessage({
    required this.text,
    required this.isUser,
    this.route,
  });

  final String text;
  final bool isUser;
  final RouteChatResponse? route;
}

class RouteChatStep {
  const RouteChatStep({
    required this.line,
    required this.from,
    required this.to,
    required this.stations,
  });

  final String line;
  final String from;
  final String to;
  final int stations;

  factory RouteChatStep.fromJson(Map<String, dynamic> json) {
    final line = json['line'];
    final from = json['from'];
    final to = json['to'];
    final stations = json['stations'];
    if (line is! String ||
        from is! String ||
        to is! String ||
        stations is! int) {
      throw const FormatException('Invalid route step response');
    }
    return RouteChatStep(line: line, from: from, to: to, stations: stations);
  }
}

class TransportCompareOption {
  const TransportCompareOption({
    required this.mode,
    required this.fareAmount,
    required this.currency,
    required this.departureAt,
  });

  factory TransportCompareOption.fromJson(Map<String, dynamic> json) {
    final mode = json['transport_type'];
    final fare = json['fare'];
    final schedule = json['schedule'];
    if (!{'train', 'microbus', 'bus'}.contains(mode) ||
        (fare != null && fare is! Map<String, dynamic>) ||
        (schedule != null && schedule is! Map<String, dynamic>)) {
      throw const FormatException('Invalid transport comparison option');
    }
    double? fareAmount;
    String? currency;
    if (fare != null) {
      final amount = fare['amount'];
      final rawCurrency = fare['currency'];
      if (amount is! num ||
          rawCurrency is! String ||
          fare['verified'] != true) {
        throw const FormatException('Invalid verified transport fare');
      }
      fareAmount = amount.toDouble();
      currency = rawCurrency;
    }
    String? departureAt;
    if (schedule != null) {
      final departure = schedule['departure_at'];
      if (departure is! String || schedule['verified'] != true) {
        throw const FormatException('Invalid verified transport schedule');
      }
      departureAt = departure;
    }
    return TransportCompareOption(
      mode: mode as String,
      fareAmount: fareAmount,
      currency: currency,
      departureAt: departureAt,
    );
  }

  final String mode;
  final double? fareAmount;
  final String? currency;
  final String? departureAt;
}

class RouteChatResponse {
  const RouteChatResponse({
    required this.routeFound,
    required this.reply,
    required this.origin,
    required this.destination,
    required this.lines,
    required this.stationsCount,
    required this.durationMin,
    required this.transfers,
    required this.steps,
    required this.durationNote,
    required this.source,
    this.nextDepartureAt,
    this.nextArrivalAt,
    this.scheduleSourceUrl,
    this.scheduleId,
    this.aiModel,
    this.predictedDepartureAt,
    this.predictedArrivalAt,
    this.predictedDelaySeconds,
    this.expectedDelayMinutes,
    this.aiReportCount,
    this.crowdLabel,
    this.confidencePercent,
    this.predictionUnavailableReason,
    this.comparisonOptions = const [],
    this.recommendedMode,
    this.recommendationReason,
    this.assistantReplyKind,
    this.nearestStationName,
    this.nearestDistanceMeters,
  });

  final bool routeFound;
  final String reply;
  final String? origin;
  final String? destination;
  final List<String> lines;
  final int? stationsCount;
  final int? durationMin;
  final int? transfers;
  final List<RouteChatStep> steps;
  final String? durationNote;
  final String? source;
  final DateTime? nextDepartureAt;
  final DateTime? nextArrivalAt;
  final String? scheduleSourceUrl;
  final String? scheduleId;
  final String? aiModel;
  final DateTime? predictedDepartureAt;
  final DateTime? predictedArrivalAt;
  final int? predictedDelaySeconds;
  final int? expectedDelayMinutes;
  final int? aiReportCount;
  final String? crowdLabel;
  final int? confidencePercent;
  final String? predictionUnavailableReason;
  final List<TransportCompareOption> comparisonOptions;
  final String? recommendedMode;
  final String? recommendationReason;
  final AssistantReplyKind? assistantReplyKind;
  final String? nearestStationName;
  final int? nearestDistanceMeters;

  factory RouteChatResponse.fromJson(Map<String, dynamic> json) {
    final routeFound = json['route_found'];
    final reply = json['reply'];
    final rawLines = json['lines'];
    final rawSteps = json['steps'];
    if (routeFound is! bool ||
        reply is! String ||
        rawLines is! List ||
        rawSteps is! List) {
      throw const FormatException('Invalid route response');
    }

    return RouteChatResponse(
      routeFound: routeFound,
      reply: reply,
      origin: _optionalString(json['origin']),
      destination: _optionalString(json['destination']),
      lines: rawLines
          .map((line) {
            if (line is! String) {
              throw const FormatException('Invalid route line');
            }
            return line;
          })
          .toList(growable: false),
      stationsCount: _optionalInt(json['stations_count']),
      durationMin: _optionalInt(json['duration_min']),
      transfers: _optionalInt(json['transfers']),
      steps: rawSteps
          .map((step) {
            if (step is! Map<String, dynamic>) {
              throw const FormatException('Invalid route step');
            }
            return RouteChatStep.fromJson(step);
          })
          .toList(growable: false),
      durationNote: _optionalString(json['duration_note']),
      source: _optionalString(json['source']),
      scheduleId: _optionalString(json['schedule_id']),
      comparisonOptions: _parseComparisonOptions(json['modes']),
    );
  }
}

List<TransportCompareOption> _parseComparisonOptions(Object? raw) {
  if (raw == null) return const [];
  if (raw is! List) {
    throw const FormatException('Invalid transport comparison options');
  }
  return raw
      .map((item) {
        if (item is! Map<String, dynamic>) {
          throw const FormatException('Invalid transport comparison option');
        }
        return TransportCompareOption.fromJson(item);
      })
      .toList(growable: false);
}

String? _optionalString(Object? value) {
  if (value == null) return null;
  if (value is String) return value;
  throw const FormatException('Invalid route text');
}

int? _optionalInt(Object? value) {
  if (value == null) return null;
  if (value is int) return value;
  throw const FormatException('Invalid route metric');
}

class AiServiceException implements Exception {
  const AiServiceException(this.message);

  final String message;

  @override
  String toString() => message;
}

class AiService {
  static const modelIdentity = 'AI تجريبي - Simulated';

  AiService({
    http.Client? client,
    Uri? tripsBaseUri,
    this.timeout = const Duration(seconds: 15),
    Future<LatLng> Function()? currentLocation,
    Future<TransitDataset> Function()? loadTransitDataset,
  }) : _client = client ?? http.Client(),
       _tripsBaseUri = tripsBaseUri ?? Uri.parse(getBaseUrl()),
       _currentLocation = currentLocation ?? LocationService().currentLocation,
       _loadTransitDataset = loadTransitDataset ?? StationService().load;

  final http.Client _client;
  final Uri _tripsBaseUri;
  final Duration timeout;
  final Future<LatLng> Function() _currentLocation;
  final Future<TransitDataset> Function() _loadTransitDataset;

  Future<void> reportActualArrival({
    required String scheduleId,
    DateTime? actualArrivalAt,
  }) async {
    await _submitReport(scheduleId, {
      'actual_arrival_at': (actualArrivalAt ?? DateTime.now())
          .toUtc()
          .toIso8601String(),
    });
  }

  Future<void> reportDelay({
    required String scheduleId,
    required int delayMinutes,
    String? note,
  }) async {
    if (delayMinutes < 1 || delayMinutes > 1440) {
      throw ArgumentError.value(
        delayMinutes,
        'delayMinutes',
        'must be between 1 and 1440',
      );
    }
    if (note != null && note.length > 280) {
      throw ArgumentError.value(note, 'note', 'must be at most 280 characters');
    }
    await _submitReport(scheduleId, {
      'report_type': 'delay',
      'delay_minutes': delayMinutes,
      if (note != null && note.trim().isNotEmpty) 'note': note.trim(),
    });
  }

  Future<void> _submitReport(
    String scheduleId,
    Map<String, Object> report,
  ) async {
    if (scheduleId.trim().isEmpty) {
      throw ArgumentError.value(scheduleId, 'scheduleId', 'must not be empty');
    }

    final uri = _tripsBaseUri.resolve('/api/ai/report');
    final http.Response response;
    try {
      response = await _client
          .post(
            uri,
            headers: const {
              'Accept': 'application/json',
              'Content-Type': 'application/json',
            },
            body: jsonEncode({'schedule_id': scheduleId, ...report}),
          )
          .timeout(timeout);
    } on TimeoutException {
      throw const AiServiceException(
        'The report could not be sent because the server timed out.',
      );
    } on http.ClientException {
      throw const AiServiceException(
        'The report could not be sent while offline.',
      );
    }

    if (response.statusCode != 201) {
      throw AiServiceException(
        'AI report API returned ${response.statusCode}: ${response.body}',
      );
    }
    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic> || decoded['status'] != 'stored') {
      throw const FormatException('Invalid arrival report response');
    }
  }

  Future<RouteChatResponse> askRoute(
    String question, {
    List<AiConversationMessage> conversationContext = const [],
  }) async {
    final normalizedQuestion = normalizeArabic(question);
    final isEnglish = RegExp(r'[A-Za-z]').hasMatch(question);
    final intent = TransitAssistantNlu.intentFor(question);
    if (intent == TransitAssistantIntent.nearestStation) {
      return _findNearestStation();
    }
    if (intent == TransitAssistantIntent.lineStatus) {
      final previousRoute = _lastCompleteRoute(conversationContext);
      return _assistantReply(
        AssistantReplyKind.lineStatusUnavailable,
        origin: previousRoute?.origin,
        destination: previousRoute?.destination,
      );
    }
    if (RegExp(
      r'best\s+(train|metro)|best\s+.*(train|metro)|'
      r'احسن\s+(قطار|مترو)|افضل\s+(قطار|مترو)|ايه\s+احسن',
      caseSensitive: false,
    ).hasMatch(isEnglish ? question : normalizedQuestion)) {
      return RouteChatResponse(
        routeFound: false,
        reply: isEnglish
            ? 'I cannot recommend a mode without verified schedule, fare, and crowd data for your route.'
            : 'لا أستطيع ترشيح وسيلة من غير مواعيد وأسعار وتقييمات زحام موثقة للمسار.',
        origin: null,
        destination: null,
        lines: const [],
        stationsCount: null,
        durationMin: null,
        transfers: null,
        steps: const [],
        durationNote: null,
        source: 'assistant',
      );
    }
    final currentPlace = TransitAssistantNlu.singlePlace(question);
    final saysCurrentPlace = RegExp(r'^(?:انا\s+في|انا\s+ب|i\s+am\s+in)')
        .hasMatch(normalizedQuestion);
    final saysFromOnly = RegExp(r'^(?:من|from)\s').hasMatch(normalizedQuestion);
    final trimmedQuestion = question.trim();
    final requestedTime = _requestedTimePattern.firstMatch(trimmedQuestion);
    final routeQuestion = requestedTime == null
        ? question
        : trimmedQuestion.substring(0, requestedTime.start).trim();
    final requestedAt = requestedTime == null
        ? null
        : _todayAt(
            int.parse(requestedTime.group(1)!),
            int.parse(requestedTime.group(2)!),
          );
    var endpoints = TransitAssistantNlu.parseRoute(routeQuestion);
    if (endpoints == null && currentPlace != null) {
      if (saysCurrentPlace) {
        final pendingDestination = _pendingDestination(conversationContext);
        if (pendingDestination != null) {
          endpoints = (currentPlace, pendingDestination);
        } else {
          return _assistantReply(
            AssistantReplyKind.currentPlaceNeedsDestination,
            origin: currentPlace,
          );
        }
      } else {
        final pendingOrigin = _pendingOrigin(conversationContext);
        final pendingDestination = _pendingDestination(conversationContext);
        if (pendingOrigin != null) {
          endpoints = (pendingOrigin, currentPlace);
        } else if (pendingDestination != null) {
          endpoints = (currentPlace, pendingDestination);
        } else if (saysFromOnly) {
          return _assistantReply(
            AssistantReplyKind.needDestination,
            origin: currentPlace,
          );
        } else {
          return _assistantReply(
            AssistantReplyKind.singlePlace,
            destination: currentPlace,
          );
        }
      }
    }
    final previousRoute = _lastCompleteRoute(conversationContext);
    if (endpoints == null && intent == TransitAssistantIntent.vagueAmount) {
      final previousMetric = _lastMetricIntent(conversationContext);
      if (previousMetric == null) {
        return _assistantReply(
          AssistantReplyKind.clarifyFareOrTime,
          origin: previousRoute?.origin,
          destination: previousRoute?.destination,
        );
      }
    }
    if (endpoints == null &&
        previousRoute != null &&
        intent != TransitAssistantIntent.general) {
      endpoints = (previousRoute.origin!, previousRoute.destination!);
    }
    final pendingOrigin = _pendingOrigin(conversationContext);
    if (endpoints == null && pendingOrigin != null) {
      return _assistantReply(
        AssistantReplyKind.needDestination,
        origin: pendingOrigin,
      );
    }
    if (endpoints == null) {
      return _assistantReply(
        AssistantReplyKind.needRoute,
        origin: previousRoute?.origin,
        destination: previousRoute?.destination,
      );
    }

    final from = endpoints.$1;
    final to = endpoints.$2;
    final originStation = from;
    final destinationStation = to;

    try {
      final queryParameters = <String, String>{
        'from': originStation,
        'to': destinationStation,
        if (requestedAt != null) 'at': requestedAt.toIso8601String(),
      };
      final compareUri = _tripsBaseUri
          .resolve('/api/trips/compare')
          .replace(queryParameters: queryParameters);
      final comparisonResponse = await _client.get(compareUri).timeout(timeout);
      if (comparisonResponse.statusCode != 200) {
        throw AiServiceException(
          'Transport comparison API returned ${comparisonResponse.statusCode}: '
          '${comparisonResponse.body}',
        );
      }
      final comparisonJson = jsonDecode(comparisonResponse.body);
      if (comparisonJson is! Map<String, dynamic>) {
        throw const FormatException('Invalid transport comparison response');
      }
      final comparisonOptions = _parseComparisonOptions(
        comparisonJson['modes'],
      );
      final recommendation = comparisonJson['recommendation'];
      String? recommendedMode;
      String? recommendationReason;
      if (recommendation != null) {
        if (recommendation is! Map<String, dynamic> ||
            !{
              'train',
              'microbus',
              'bus',
            }.contains(recommendation['transport_type']) ||
            recommendation['reason'] is! String) {
          throw const FormatException('Invalid transport recommendation');
        }
        recommendedMode = recommendation['transport_type'] as String;
        recommendationReason = recommendation['reason'] as String;
      }
      final schedulesUri = _tripsBaseUri
          .resolve('/api/trips/next')
          .replace(queryParameters: queryParameters);
      final response = await _client.get(schedulesUri).timeout(timeout);
      if (response.statusCode != 200) {
        throw AiServiceException(
          'Transit API returned ${response.statusCode}: ${response.body}',
        );
      }
      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic> || decoded['schedules'] is! List) {
        throw const FormatException('Invalid verified-schedule response');
      }
      final schedules = decoded['schedules'] as List<dynamic>;
      if (decoded['status'] != 'available' || schedules.isEmpty) {
        return _unavailableRoute(
          originStation,
          destinationStation,
          isEnglish
              ? 'No verified schedule is available for this route yet.'
              : 'مواعيد موثقة غير متاحة لهذا المسار حتى الآن.',
          comparisonOptions: comparisonOptions,
          recommendedMode: recommendedMode,
          recommendationReason: recommendationReason,
        );
      }
      final schedule = schedules.first;
      if (schedule is! Map<String, dynamic> ||
          schedule['id'] is! String ||
          (schedule['id'] as String).isEmpty ||
          schedule['verified'] != true ||
          schedule['departure_at'] is! String ||
          schedule['arrival_at'] is! String ||
          schedule['source_url'] is! String) {
        throw const FormatException('Invalid verified schedule record');
      }
      final departureAt = DateTime.parse(schedule['departure_at'] as String);
      final arrivalAt = DateTime.parse(schedule['arrival_at'] as String);
      final sourceUrl = schedule['source_url'] as String;
      final sourceUri = Uri.tryParse(sourceUrl);
      if (sourceUri == null ||
          !{'http', 'https'}.contains(sourceUri.scheme) ||
          sourceUri.host.isEmpty ||
          !arrivalAt.isAfter(departureAt)) {
        throw const FormatException('Invalid verified schedule provenance');
      }

      final predictionUri = _tripsBaseUri
          .resolve('/api/ai/prediction')
          .replace(queryParameters: queryParameters);
      final predictionResponse = await _client
          .get(predictionUri)
          .timeout(timeout);
      if (predictionResponse.statusCode != 200) {
        throw AiServiceException(
          'AI API returned ${predictionResponse.statusCode}: '
          '${predictionResponse.body}',
        );
      }
      final predictionJson = jsonDecode(predictionResponse.body);
      if (predictionJson is! Map<String, dynamic> ||
          predictionJson['model'] != modelIdentity ||
          predictionJson['model_type'] != 'rule_based_not_lstm') {
        throw const FormatException('Invalid rule-based AI response');
      }

      DateTime? predictedDepartureAt;
      DateTime? predictedArrivalAt;
      int? predictedDelaySeconds;
      int? expectedDelayMinutes;
      int? aiReportCount;
      String? crowdLabel;
      int? confidencePercent;
      String? predictionUnavailableReason;
      if (predictionJson['status'] == 'available') {
        final prediction = predictionJson['prediction'];
        if (prediction is! Map<String, dynamic> ||
            prediction['predicted_departure_at'] is! String ||
            prediction['predicted_arrival_at'] is! String ||
            prediction['delay_seconds'] is! int ||
            prediction['expected_delay_minutes'] is! int ||
            prediction['confidence_percent'] is! int ||
            prediction['label'] != '[AI] متوقع' ||
            prediction['based_on_report_count'] is! int ||
            (prediction['based_on_report_count'] as int) < 3 ||
            (prediction['crowd_label'] != null &&
                prediction['crowd_label'] is! String)) {
          throw const FormatException('Invalid rule-based prediction');
        }
        predictedDepartureAt = DateTime.parse(
          prediction['predicted_departure_at'] as String,
        );
        predictedArrivalAt = DateTime.parse(
          prediction['predicted_arrival_at'] as String,
        );
        predictedDelaySeconds = prediction['delay_seconds'] as int;
        expectedDelayMinutes = prediction['expected_delay_minutes'] as int;
        confidencePercent = prediction['confidence_percent'] as int;
        crowdLabel = prediction['crowd_label'] as String?;
        aiReportCount = prediction['based_on_report_count'] as int;
      } else if (predictionJson['status'] == 'unavailable') {
        predictionUnavailableReason =
            predictionJson['reason'] as String? ?? 'insufficient_data';
      } else {
        throw const FormatException('Unknown rule-based prediction status');
      }

      final durationMinutes = arrivalAt.difference(departureAt).inMinutes;
      final reply = StringBuffer(
        isEnglish
            ? 'Verified next trip: ${_formatClock(departureAt.toLocal())}. '
                  'Arrival: ${_formatClock(arrivalAt.toLocal())}.'
            : 'الرحلة الموثقة القادمة: ${_formatClock(departureAt.toLocal())}. '
                  'الوصول المجدول: ${_formatClock(arrivalAt.toLocal())}.',
      );
      if (predictedDepartureAt != null &&
          predictedArrivalAt != null &&
          predictedDelaySeconds != null &&
          expectedDelayMinutes != null &&
          confidencePercent != null) {
        final minutes = expectedDelayMinutes;
        final departureTime = _formatClock(predictedDepartureAt.toLocal());
        reply.write(
          isEnglish
              ? ' [AI] Expected departure: $departureTime; '
                    'expected delay $minutes min; crowd: '
                    '${crowdLabel ?? 'unavailable'}; based on '
                    '$aiReportCount delayed trips.'
              : ' [AI] متوقع المغادرة $departureTime؛ '
                    'تأخير متوقع $minutes دقيقة؛ الزحام '
                    '${crowdLabel ?? 'غير متاح'}؛ بناءً على '
                    '$aiReportCount رحلات متأخرة.',
        );
      } else {
        reply.write(
          isEnglish
              ? ' [AI] Expected delay is unavailable until recent reports are available.'
              : ' [AI] التوقيت المتوقع غير متاح حتى تتوفر بلاغات فعلية حديثة.',
        );
      }
      return RouteChatResponse(
        routeFound: true,
        reply: reply.toString(),
        origin: originStation,
        destination: destinationStation,
        lines: const [],
        stationsCount: null,
        durationMin: durationMinutes,
        transfers: null,
        steps: const [],
        durationNote: isEnglish
            ? 'Schedule source: $sourceUrl'
            : 'مصدر الجدول: $sourceUrl',
        source: 'verified_schedule_api',
        nextDepartureAt: departureAt,
        nextArrivalAt: arrivalAt,
        scheduleSourceUrl: sourceUrl,
        scheduleId: schedule['id'] as String,
        aiModel: modelIdentity,
        predictedDepartureAt: predictedDepartureAt,
        predictedArrivalAt: predictedArrivalAt,
        predictedDelaySeconds: predictedDelaySeconds,
        expectedDelayMinutes: expectedDelayMinutes,
        aiReportCount: aiReportCount,
        crowdLabel: crowdLabel,
        confidencePercent: confidencePercent,
        predictionUnavailableReason: predictionUnavailableReason,
        comparisonOptions: comparisonOptions,
        recommendedMode: recommendedMode,
        recommendationReason: recommendationReason,
      );
    } on TimeoutException {
      return _unavailableRoute(
        originStation,
        destinationStation,
        isEnglish
            ? 'Transit data is unavailable because the server did not respond.'
            : 'بيانات الرحلات غير متاحة لأن الخادم لم يستجب.',
      );
    } on http.ClientException {
      return _unavailableRoute(
        originStation,
        destinationStation,
        isEnglish
            ? 'Transit data is unavailable while offline.'
            : 'بيانات الرحلات غير متاحة دون اتصال بالإنترنت.',
      );
    }
  }

  Future<RouteChatResponse> _findNearestStation() async {
    final LatLng location;
    try {
      location = await _currentLocation();
    } on LocationAccessException {
      return _assistantReply(AssistantReplyKind.nearestLocationRequired);
    }

    final TransitDataset dataset;
    try {
      dataset = await _loadTransitDataset();
    } on FormatException {
      return _assistantReply(AssistantReplyKind.nearestUnavailable);
    }

    final candidates =
        dataset.stations
            .where(
              (station) =>
                  station.country == 'EG' &&
                  !station.isDemo &&
                  station.types.isNotEmpty &&
                  station.hasCoordinates,
            )
            .map(
              (station) => (
                station: station,
                distance: NearestStationService.distanceMeters(
                  location.latitude,
                  location.longitude,
                  station.lat,
                  station.lng,
                ),
              ),
            )
            .toList()
          ..sort((first, second) => first.distance.compareTo(second.distance));
    if (candidates.isEmpty) {
      return _assistantReply(AssistantReplyKind.nearestUnavailable);
    }

    final nearest = candidates.first;
    return RouteChatResponse(
      routeFound: false,
      reply: '',
      origin: null,
      destination: null,
      lines: const [],
      stationsCount: null,
      durationMin: null,
      transfers: null,
      steps: const [],
      durationNote: null,
      source: 'local_station_dataset',
      assistantReplyKind: AssistantReplyKind.nearestStation,
      nearestStationName: nearest.station.nameAr,
      nearestDistanceMeters: nearest.distance.round(),
    );
  }

  RouteChatResponse _assistantReply(
    AssistantReplyKind kind, {
    String? origin,
    String? destination,
  }) => RouteChatResponse(
    routeFound: false,
    reply: '',
    origin: origin,
    destination: destination,
    lines: const [],
    stationsCount: null,
    durationMin: null,
    transfers: null,
    steps: const [],
    durationNote: null,
    source: 'assistant',
    assistantReplyKind: kind,
  );

  RouteChatResponse? _lastCompleteRoute(List<AiConversationMessage> context) {
    for (final message in context.reversed) {
      final route = message.route;
      if (route?.origin != null && route?.destination != null) return route;
    }
    return null;
  }

  String? _pendingDestination(List<AiConversationMessage> context) {
    for (final message in context.reversed) {
      final route = message.route;
      if (route?.assistantReplyKind == AssistantReplyKind.singlePlace) {
        return route?.destination;
      }
    }
    return null;
  }

  String? _pendingOrigin(List<AiConversationMessage> context) {
    for (final message in context.reversed) {
      final route = message.route;
      if (route?.assistantReplyKind ==
          AssistantReplyKind.currentPlaceNeedsDestination) {
        return route?.origin;
      }
    }
    return null;
  }

  TransitAssistantIntent? _lastMetricIntent(
    List<AiConversationMessage> context,
  ) {
    for (final message in context.reversed) {
      if (!message.isUser) continue;
      final intent = TransitAssistantNlu.intentFor(message.text);
      if ({
        TransitAssistantIntent.fare,
        TransitAssistantIntent.arrivalTime,
      }.contains(intent)) {
        return intent;
      }
    }
    return null;
  }

  RouteChatResponse _unavailableRoute(
    String origin,
    String destination,
    String message, {
    List<TransportCompareOption> comparisonOptions = const [],
    String? recommendedMode,
    String? recommendationReason,
  }) => RouteChatResponse(
    routeFound: false,
    reply: message,
    origin: origin,
    destination: destination,
    lines: const [],
    stationsCount: null,
    durationMin: null,
    transfers: null,
    steps: const [],
    durationNote: null,
    source: 'unavailable',
    comparisonOptions: comparisonOptions,
    recommendedMode: recommendedMode,
    recommendationReason: recommendationReason,
  );

  static String _formatClock(DateTime value) =>
      '${value.hour.toString().padLeft(2, '0')}:'
      '${value.minute.toString().padLeft(2, '0')}';

  static final _requestedTimePattern = RegExp(
    r'(?:الساعة\s*|at\s*)?([01]?\d|2[0-3]):([0-5]\d)\s*$',
    caseSensitive: false,
  );

  static DateTime _todayAt(int hour, int minute) {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day, hour, minute).toUtc();
  }
}
