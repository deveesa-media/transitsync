import 'package:flutter/foundation.dart';

const trainRouteTypes = <String>[
  pendingTrainRouteValue,
  'روسي',
  'تحيا مصر',
  'إسباني',
  'فرنساوي',
  'خاص',
  'VIP',
  'تالجو',
  'نوم',
];

const pendingTrainRouteValue = 'بانتظار التأكيد';
const verifiedTrainStopsStatus = 'verified';
const pendingTrainStopsStatus = 'pending';

const trainRouteClasses = <String>[
  pendingTrainRouteValue,
  'أولى',
  'ثانية',
  'ثالثة مكيفة',
  'ثالثة عادية',
  'VIP',
  'نوم',
];

@immutable
class TrainRoute {
  const TrainRoute({
    required this.id,
    required this.from,
    required this.to,
    required this.fromStationId,
    required this.toStationId,
    required this.trainType,
    required this.trainNumber,
    required this.classType,
    required this.price,
    this.firstClassPrice,
    this.secondClassPrice,
    required this.departureTime,
    required this.arrivalTime,
    required this.duration,
    required this.stops,
    this.stopNames = const [],
    required this.isAC,
    required this.isActive,
    this.isVerified = false,
    this.stopsStatus = pendingTrainStopsStatus,
    this.verificationSource,
  });

  factory TrainRoute.fromLocalJson(Map<String, dynamic> json) {
    final id = json['id'];
    if (id is! String || id.trim().isEmpty) {
      throw const FormatException('Train route seed needs a non-empty id.');
    }
    return TrainRoute._fromJson(id, json);
  }

  factory TrainRoute.fromFirestore(String id, Map<String, dynamic> json) =>
      TrainRoute._fromJson(id, json);

  factory TrainRoute._fromJson(String id, Map<String, dynamic> json) {
    const requiredFields = {
      'from',
      'to',
      'fromStationId',
      'toStationId',
      'trainType',
      'trainNumber',
      'classType',
      'price',
      'departureTime',
      'arrivalTime',
      'duration',
      'stops',
      'isAC',
      'isActive',
    };
    const optionalFields = {
      'stopNames',
      'isVerified',
      'verificationSource',
      'firstClassPrice',
      'secondClassPrice',
      'stopsStatus',
      'source',
      'status',
    };
    final unexpected = json.keys.toSet().difference({
      ...requiredFields,
      ...optionalFields,
      'id',
    });
    final missing = requiredFields.difference(json.keys.toSet());
    if (missing.isNotEmpty || unexpected.isNotEmpty) {
      throw FormatException(
        'train_routes/$id has missing fields $missing or unexpected fields $unexpected.',
      );
    }

    String stringField(String key) {
      final value = json[key];
      if (value is! String || value.trim().isEmpty) {
        throw FormatException(
          'train_routes/$id.$key must be a non-empty string.',
        );
      }
      return value.trim();
    }

    String? nullableStringField(String key) {
      final value = json[key];
      if (value == null) return null;
      if (value is! String || value.trim().isEmpty) {
        throw FormatException(
          'train_routes/$id.$key must be a non-empty string or null.',
        );
      }
      return value.trim();
    }

    final from = stringField('from');
    final to = stringField('to');
    final fromStationId = stringField('fromStationId');
    final toStationId = stringField('toStationId');
    final trainType = stringField('trainType');
    final trainNumber = stringField('trainNumber');
    final classType = stringField('classType');
    final departureTime = nullableStringField('departureTime');
    final arrivalTime = nullableStringField('arrivalTime');
    final duration = nullableStringField('duration');
    final price = json['price'];
    final firstClassPrice = json['firstClassPrice'];
    final secondClassPrice = json['secondClassPrice'];
    final stops = json['stops'];
    final rawStopNames = json['stopNames'];
    final isAC = json['isAC'];
    final isActive = json['isActive'];
    final isVerified = json['isVerified'] ?? false;
    final stopsStatus = json['stopsStatus'] ?? pendingTrainStopsStatus;
    final verificationSource = json['verificationSource'];
    final source = json['source'];
    final status = json['status'];
    final stopNames = rawStopNames == null
        ? const <String>[]
        : rawStopNames is List
        ? rawStopNames
              .map((item) {
                if (item is! String ||
                    item.trim().isEmpty ||
                    item.length > 120) {
                  throw FormatException(
                    'train_routes/$id.stopNames must contain non-empty station names.',
                  );
                }
                return item.trim();
              })
              .toList(growable: false)
        : throw FormatException('train_routes/$id.stopNames must be a list.');
    final sourceUri = verificationSource is String
        ? Uri.tryParse(verificationSource)
        : null;
    final sourceIsValid =
        source == null ||
        (source is Map<String, dynamic> &&
            source['source_url'] is String &&
            (source['source_url'] as String).trim().isNotEmpty &&
            source['source_name'] is String &&
            (source['source_name'] as String).trim().isNotEmpty &&
            source['retrieved_at'] is String &&
            DateTime.tryParse(source['retrieved_at'] as String) != null &&
            {'high', 'medium', 'low'}.contains(source['confidence']));

    if (id.trim().isEmpty ||
        id.length > 120 ||
        from.length > 100 ||
        to.length > 100 ||
        fromStationId.length > 120 ||
        toStationId.length > 120 ||
        trainNumber.length > 20 ||
        (duration != null && duration.length > 16) ||
        fromStationId == toStationId ||
        !trainRouteTypes.contains(trainType) ||
        !trainRouteClasses.contains(classType) ||
        (trainNumber != pendingTrainRouteValue &&
            !RegExp(r'^[0-9]{1,8}$').hasMatch(trainNumber)) ||
        (departureTime != null && !_isClock(departureTime)) ||
        (arrivalTime != null && !_isClock(arrivalTime)) ||
        (duration != null && !_isDuration(duration)) ||
        (price != null &&
            (price is! num || !price.isFinite || price < 0 || price > 10000)) ||
        (firstClassPrice != null &&
            (firstClassPrice is! num ||
                !firstClassPrice.isFinite ||
                firstClassPrice < 0 ||
                firstClassPrice > 10000)) ||
        (secondClassPrice != null &&
            (secondClassPrice is! num ||
                !secondClassPrice.isFinite ||
                secondClassPrice < 0 ||
                secondClassPrice > 10000)) ||
        stops is! int ||
        stops < 0 ||
        stops > 100 ||
        (isAC != null && isAC is! bool) ||
        (isActive != null && isActive is! bool) ||
        stopNames.length > 30 ||
        isVerified is! bool ||
        stopsStatus is! String ||
        !{
          verifiedTrainStopsStatus,
          pendingTrainStopsStatus,
        }.contains(stopsStatus) ||
        (stopsStatus == verifiedTrainStopsStatus &&
            stopNames.length != stops) ||
        (verificationSource != null &&
            (verificationSource is! String ||
                verificationSource.trim().isEmpty ||
                sourceUri == null ||
                sourceUri.scheme != 'https' ||
                !sourceUri.hasAuthority ||
                !_isEnrHost(sourceUri.host))) ||
        !sourceIsValid ||
        (status != null &&
            (status is! String ||
                !{'verified', 'needs_review'}.contains(status))) ||
        (isVerified &&
            (sourceUri == null ||
                !_isEnrHost(sourceUri.host) ||
                trainType == pendingTrainRouteValue ||
                trainNumber == pendingTrainRouteValue ||
                (price == null &&
                    firstClassPrice == null &&
                    secondClassPrice == null) ||
                departureTime == null ||
                arrivalTime == null ||
                duration == null ||
                isAC == null ||
                isActive == null ||
                (stopsStatus == pendingTrainStopsStatus &&
                    (stops != 0 || stopNames.isNotEmpty))))) {
      throw FormatException('train_routes/$id contains invalid values.');
    }
    return TrainRoute(
      id: id,
      from: from,
      to: to,
      fromStationId: fromStationId,
      toStationId: toStationId,
      trainType: trainType,
      trainNumber: trainNumber,
      classType: classType,
      price: (price as num?)?.toDouble(),
      firstClassPrice: (firstClassPrice as num?)?.toDouble(),
      secondClassPrice: (secondClassPrice as num?)?.toDouble(),
      departureTime: departureTime,
      arrivalTime: arrivalTime,
      duration: duration,
      stops: stops,
      stopNames: List.unmodifiable(stopNames),
      isAC: isAC as bool?,
      isActive: isActive as bool?,
      isVerified: isVerified,
      stopsStatus: stopsStatus,
      verificationSource: verificationSource as String?,
    );
  }

  static final _clockPattern = RegExp(r'^(?:[01]\d|2[0-3]):[0-5]\d$');
  static final _durationPattern = RegExp(r'^(\d{1,3})h ([0-5]\d)m$');

  static bool _isClock(String value) => _clockPattern.hasMatch(value);

  static bool _isDuration(String value) => _durationPattern.hasMatch(value);

  static bool _isEnrHost(String host) {
    final normalized = host.toLowerCase();
    return normalized == 'enr.gov.eg' || normalized.endsWith('.enr.gov.eg');
  }

  final String id;
  final String from;
  final String to;
  final String fromStationId;
  final String toStationId;
  final String trainType;
  final String trainNumber;
  final String classType;
  final double? price;
  final double? firstClassPrice;
  final double? secondClassPrice;
  final String? departureTime;
  final String? arrivalTime;
  final String? duration;
  final int stops;
  final List<String> stopNames;
  final bool? isAC;
  final bool? isActive;
  final bool isVerified;
  final String stopsStatus;
  final String? verificationSource;

  int? get durationMinutes {
    final value = duration;
    if (value == null) return null;
    final match = _durationPattern.firstMatch(value)!;
    return int.parse(match.group(1)!) * 60 + int.parse(match.group(2)!);
  }

  Map<String, Object?> toFirestore() => {
    'from': from,
    'to': to,
    'fromStationId': fromStationId,
    'toStationId': toStationId,
    'trainType': trainType,
    'trainNumber': trainNumber,
    'classType': classType,
    'price': price,
    'firstClassPrice': firstClassPrice,
    'secondClassPrice': secondClassPrice,
    'departureTime': departureTime,
    'arrivalTime': arrivalTime,
    'duration': duration,
    'stops': stops,
    'stopNames': stopNames,
    'isAC': isAC,
    'isActive': isActive,
    'isVerified': isVerified,
    'stopsStatus': stopsStatus,
    'verificationSource': ?verificationSource,
  };

  TrainRoute copyWith({
    String? id,
    String? from,
    String? to,
    String? fromStationId,
    String? toStationId,
    String? trainType,
    String? trainNumber,
    String? classType,
    double? price,
    double? firstClassPrice,
    double? secondClassPrice,
    String? departureTime,
    String? arrivalTime,
    String? duration,
    int? stops,
    List<String>? stopNames,
    bool? isAC,
    bool? isActive,
    bool? isVerified,
    String? stopsStatus,
    String? verificationSource,
  }) => TrainRoute(
    id: id ?? this.id,
    from: from ?? this.from,
    to: to ?? this.to,
    fromStationId: fromStationId ?? this.fromStationId,
    toStationId: toStationId ?? this.toStationId,
    trainType: trainType ?? this.trainType,
    trainNumber: trainNumber ?? this.trainNumber,
    classType: classType ?? this.classType,
    price: price ?? this.price,
    firstClassPrice: firstClassPrice ?? this.firstClassPrice,
    secondClassPrice: secondClassPrice ?? this.secondClassPrice,
    departureTime: departureTime ?? this.departureTime,
    arrivalTime: arrivalTime ?? this.arrivalTime,
    duration: duration ?? this.duration,
    stops: stops ?? this.stops,
    stopNames: stopNames ?? this.stopNames,
    isAC: isAC ?? this.isAC,
    isActive: isActive ?? this.isActive,
    isVerified: isVerified ?? this.isVerified,
    stopsStatus: stopsStatus ?? this.stopsStatus,
    verificationSource: verificationSource ?? this.verificationSource,
  );
}

enum TrainRouteSort { price, duration, departure }

List<TrainRoute> filterAndSortTrainRoutes(
  Iterable<TrainRoute> routes, {
  String? trainType,
  TrainRouteSort sort = TrainRouteSort.price,
  bool activeOnly = true,
  bool verifiedOnly = true,
}) {
  final result = routes
      .where(
        (route) =>
            (!activeOnly || route.isActive == true) &&
            (!verifiedOnly || route.isVerified) &&
            (trainType == null || route.trainType == trainType),
      )
      .toList();
  result.sort((first, second) {
    final order = switch (sort) {
      TrainRouteSort.price => _compareNullable(
        _lowestFare(first),
        _lowestFare(second),
        (a, b) => a.compareTo(b),
      ),
      TrainRouteSort.duration => _compareNullable(
        first.durationMinutes,
        second.durationMinutes,
        (a, b) => a.compareTo(b),
      ),
      TrainRouteSort.departure => _compareNullable(
        first.departureTime,
        second.departureTime,
        (a, b) => a.compareTo(b),
      ),
    };
    if (order != 0) return order;
    return _compareNullable(
      first.departureTime,
      second.departureTime,
      (a, b) => a.compareTo(b),
    );
  });
  return List<TrainRoute>.unmodifiable(result);
}

double? _lowestFare(TrainRoute route) {
  final fares = [
    route.price,
    route.firstClassPrice,
    route.secondClassPrice,
  ].whereType<double>();
  return fares.isEmpty ? null : fares.reduce((a, b) => a < b ? a : b);
}

int _compareNullable<T extends Comparable<T>>(
  T? first,
  T? second,
  int Function(T, T) compare,
) {
  if (first == null) return second == null ? 0 : 1;
  if (second == null) return -1;
  return compare(first, second);
}
