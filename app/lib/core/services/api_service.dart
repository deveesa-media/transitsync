import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show AssetBundle, rootBundle;
import 'package:http/http.dart' as http;

import '../config/app_config.dart';
import '../data/egypt_governorates.dart';
import '../models/transit_data.dart';
import '../utils/egypt_transit_regions.dart';

/// THE ONLY PLACE that knows where the data comes from.
///
/// The canonical transit source is the FINAL dataset.
abstract final class ApiConfig {
  /// Kept for compatibility with the optional HTTP data source.
  static const String baseUrl = AppConfig.apiBaseUrl;

  /// A configured backend must return the FINAL dataset shape.
  static const String datasetPath = '/api/v1/transit-data';

  static const String assetPath = 'assets/data/egypt_transit_FINAL.json';

  static const Duration timeout = Duration(seconds: 20);

  static bool get useBackend => baseUrl.isNotEmpty;

  static Uri get datasetUri {
    final root = baseUrl.endsWith('/')
        ? baseUrl.substring(0, baseUrl.length - 1)
        : baseUrl;
    return Uri.parse('$root$datasetPath');
  }
}

class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => 'ApiException(${statusCode ?? '-'}): $message';
}

/// Anything that can produce the dataset. Tests can plug in their own.
abstract interface class TransitDataSource {
  Future<TransitDataset> load();
}

abstract interface class FinalTransitDataSource {
  Future<FinalTransitDataset> load();
}

class FinalTransitDataset {
  const FinalTransitDataset({
    required this.metadata,
    required this.stations,
    required this.trips,
  });

  final Map<String, dynamic> metadata;
  final List<Map<String, dynamic>> stations;
  final List<Map<String, dynamic>> trips;

  Map<String, dynamic> toJson() => {
    'metadata': metadata,
    'stations': stations,
    'trips': trips,
  };
}

class FinalAssetTransitDataSource implements FinalTransitDataSource {
  FinalAssetTransitDataSource({AssetBundle? bundle, String? path})
    : _bundle = bundle ?? rootBundle,
      _path = path ?? ApiConfig.assetPath;

  final AssetBundle _bundle;
  final String _path;

  @override
  Future<FinalTransitDataset> load() async {
    try {
      return await compute(
        parseFinalTransitDataset,
        await _bundle.loadString(_path),
      );
    } on FormatException catch (error) {
      throw ApiException('Invalid FINAL data: ${error.message}');
    } catch (error) {
      throw ApiException('Could not read $_path: $error');
    }
  }
}

/// Parses off the UI thread (on the web it simply runs inline).
Future<TransitDataset> _parse(String body) async {
  return compute(parseTransitDataset, body);
}

/// Top-level so `compute` can send it to another isolate.
TransitDataset parseTransitDataset(String body) {
  return transitDatasetFromFinal(parseFinalTransitDataset(body));
}

FinalTransitDataset parseFinalTransitDataset(String body) {
  final decoded = jsonDecode(body);
  if (decoded is! Map<String, dynamic>) {
    throw const FormatException('FINAL data root must be a JSON object.');
  }
  final metadata = decoded['metadata'];
  if (metadata is! Map<String, dynamic> ||
      metadata['verified_stations'] != 412 ||
      metadata['manual_trips'] != 912 ||
      metadata['total_stations'] != 415 ||
      metadata['source'] != 'enr.gov.eg manual') {
    throw const FormatException('FINAL metadata does not match its contract.');
  }
  final stations = _readFinalRecords(decoded['stations'], 'stations');
  final trips = _readFinalRecords(decoded['trips'], 'trips');
  if (stations.length != 415 || trips.length != 912) {
    throw const FormatException(
      'FINAL station and trip counts do not match its metadata contract.',
    );
  }
  final stationNames = <String>{};
  final stationIds = <String>{};
  for (var index = 0; index < stations.length; index++) {
    final station = stations[index];
    final id = station['id'];
    final name = _finalStationName(station, index);
    if (id is! String ||
        id.trim().isEmpty ||
        id.contains('/') ||
        !stationIds.add(id) ||
        !stationNames.add(name)) {
      throw FormatException('FINAL station ${index + 1} is invalid.');
    }
  }
  for (var index = 0; index < trips.length; index++) {
    final trip = trips[index];
    final fares = trip['fares'];
    if (trip['from'] is! String ||
        !stationNames.contains(trip['from']) ||
        trip['to'] is! String ||
        !stationNames.contains(trip['to']) ||
        trip['from'] == trip['to'] ||
        trip['departure'] is! String ||
        trip['arrival'] is! String ||
        trip['source'] != 'manual_enr' ||
        trip['status'] != 'verified' ||
        fares is! List ||
        fares.isEmpty ||
        fares.any(
          (fare) =>
              fare is! Map<String, dynamic> ||
              (fare['price'] != null &&
                  (fare['price'] is! num || (fare['price'] as num) <= 0)),
        )) {
      throw FormatException('FINAL trip ${index + 1} is invalid.');
    }
  }
  return FinalTransitDataset(
    metadata: Map<String, dynamic>.unmodifiable(metadata),
    stations: List<Map<String, dynamic>>.unmodifiable(stations),
    trips: List<Map<String, dynamic>>.unmodifiable(trips),
  );
}

String _finalStationName(Map<String, dynamic> station, int index) {
  final name = station['name'];
  if (name is String && name.trim().isNotEmpty) return name.trim();
  final arabicName = station['name_ar'];
  if (arabicName is String && arabicName.trim().isNotEmpty) {
    return arabicName.trim();
  }
  throw FormatException('FINAL station ${index + 1} has no Arabic name.');
}

String _finalStationGovernorate(
  Map<String, dynamic> station, {
  required String name,
  required double? latitude,
  required double? longitude,
}) {
  final city = station['city'];
  final cityName = city is String ? city.trim() : '';
  final englishName = station['name_en'];
  final mappedName = egyptGovernorateName(
    'EG',
    cityName,
    nameAr: name,
    nameEn: englishName is String ? englishName : null,
  );
  final mappedGovernorate = egyptGovernorates
      .where((item) => item.name.of('ar') == mappedName)
      .firstOrNull;
  if (mappedGovernorate != null) return mappedGovernorate.name.of('en');

  if (latitude == null ||
      longitude == null ||
      !latitude.isFinite ||
      !longitude.isFinite ||
      latitude < -90 ||
      latitude > 90 ||
      longitude < -180 ||
      longitude > 180) {
    throw FormatException(
      'FINAL station "$name" has no city mapping or usable coordinates.',
    );
  }

  final longitudeScale = math.cos(latitude * math.pi / 180);
  final nearestGovernorate = egyptGovernorates.reduce((nearest, candidate) {
    final nearestDistance =
        math.pow(latitude - nearest.latitude, 2) +
        math.pow((longitude - nearest.longitude) * longitudeScale, 2);
    final candidateDistance =
        math.pow(latitude - candidate.latitude, 2) +
        math.pow((longitude - candidate.longitude) * longitudeScale, 2);
    return candidateDistance < nearestDistance ? candidate : nearest;
  });
  return nearestGovernorate.name.of('en');
}

List<Map<String, dynamic>> _readFinalRecords(Object? value, String field) {
  if (value is! List || value.any((item) => item is! Map<String, dynamic>)) {
    throw FormatException('FINAL "$field" must be a list of objects.');
  }
  return value
      .cast<Map<String, dynamic>>()
      .map(Map<String, dynamic>.unmodifiable)
      .toList(growable: false);
}

TransitDataset transitDatasetFromFinal(FinalTransitDataset finalData) {
  final stationIdByName = {
    for (var index = 0; index < finalData.stations.length; index++)
      _finalStationName(finalData.stations[index], index):
          finalData.stations[index]['id']! as String,
  };
  final stations = finalData.stations.indexed
      .map((entry) {
        final index = entry.$1;
        final station = entry.$2;
        final latitude = station['lat'];
        final longitude = station['lng'];
        final name = _finalStationName(station, index);
        final englishName = (station['name_en'] as String?)?.trim();
        final latitudeValue = latitude is num ? latitude.toDouble() : null;
        final longitudeValue = longitude is num ? longitude.toDouble() : null;
        return TransitStation(
          id: station['id']! as String,
          nameAr: name,
          nameEn: englishName == null || englishName.isEmpty
              ? name
              : englishName,
          city: station['city'] as String? ?? '',
          governorate: _finalStationGovernorate(
            station,
            name: name,
            latitude: latitudeValue,
            longitude: longitudeValue,
          ),
          country: 'EG',
          lat: latitudeValue,
          lng: longitudeValue,
          types: const [TransportType.train],
          source: DataSource.official,
          sourceRef: station['source_ref'] as String?,
          approx: station['approx'] as bool?,
          verificationStatus: station['verified'] == true ? 'verified' : null,
        );
      })
      .toList(growable: false);
  final routes = <TransitRoute>[];
  final stationIdsByTrain = <String, List<String>>{};
  for (final trip in finalData.trips) {
    final from = stationIdByName[trip['from']];
    final to = stationIdByName[trip['to']];
    if (from == null || to == null) continue;
    final trainNumber = trip['trainNumber'];
    final trainCode = switch (trainNumber) {
      num value => value.toString(),
      String value => value.trim(),
      _ => '',
    };
    final lineId = trainCode.isEmpty ? null : 'enr-train-$trainCode';
    if (lineId != null) {
      final stationIds = stationIdsByTrain.putIfAbsent(
        trainCode,
        () => <String>[],
      );
      if (!stationIds.contains(from)) stationIds.add(from);
      if (!stationIds.contains(to)) stationIds.add(to);
    }
    final key =
        '${trip['trainNumber']}|${trip['from']}|${trip['to']}|${trip['departure']}';
    routes.add(
      TransitRoute(
        id: 'manual-enr-${base64Url.encode(utf8.encode(key)).replaceAll('=', '')}',
        lineId: lineId,
        fromStationId: from,
        toStationId: to,
        transportType: TransportType.train,
        company: 'ENR',
        departure: trip['departure']! as String,
        arrival: trip['arrival']! as String,
        source: DataSource.official,
        sourceRef: trip['source_ref'] as String?,
      ),
    );
  }
  final lines = stationIdsByTrain.entries
      .where((entry) => entry.value.length >= 2)
      .map(
        (entry) => TransitLine(
          id: 'enr-train-${entry.key}',
          code: entry.key,
          nameAr: 'قطار ${entry.key}',
          nameEn: 'Train ${entry.key}',
          transportType: TransportType.train,
          company: 'ENR',
          city: 'Egypt',
          country: 'EG',
          stationIds: List.unmodifiable(entry.value),
          source: DataSource.official,
        ),
      )
      .toList(growable: false);
  return TransitDataset(stations: stations, lines: lines, routes: routes);
}

class AssetTransitDataSource implements TransitDataSource {
  AssetTransitDataSource({AssetBundle? bundle, String? path})
    : _bundle = bundle ?? rootBundle,
      _path = path ?? ApiConfig.assetPath;

  final AssetBundle _bundle;
  final String _path;

  @override
  Future<TransitDataset> load() async {
    try {
      return await _parse(await _bundle.loadString(_path));
    } on FormatException catch (error) {
      throw ApiException('Bad data file: ${error.message}');
    } catch (error) {
      throw ApiException('Could not read $_path: $error');
    }
  }
}

class BundledTransitDataSource implements TransitDataSource {
  @override
  Future<TransitDataset> load() =>
      AssetTransitDataSource(path: ApiConfig.assetPath).load();
}

class HttpTransitDataSource implements TransitDataSource {
  HttpTransitDataSource({
    Uri? endpoint,
    http.Client? client,
    Duration? timeout,
    this.readCache,
    this.writeCache,
    this.fallback,
  }) : _endpoint = endpoint ?? ApiConfig.datasetUri,
       _client = client ?? http.Client(),
       _timeout = timeout ?? ApiConfig.timeout;

  final Uri _endpoint;
  final http.Client _client;
  final Duration _timeout;
  final Future<String?> Function()? readCache;
  final Future<void> Function(String body)? writeCache;
  final TransitDataSource? fallback;

  @override
  Future<TransitDataset> load() async {
    final http.Response response;
    try {
      response = await _client
          .get(_endpoint, headers: const {'Accept': 'application/json'})
          .timeout(_timeout);
    } on TimeoutException {
      return _useOfflineData(
        const ApiException('The server took too long to answer'),
      );
    } catch (error) {
      return _useOfflineData(
        ApiException('Could not reach the server: $error'),
      );
    }
    if (response.statusCode != 200) {
      return _useOfflineData(
        ApiException(
          'Unexpected answer from the server',
          statusCode: response.statusCode,
        ),
      );
    }
    try {
      final body = utf8.decode(response.bodyBytes);
      final dataset = await _parse(body);
      await writeCache?.call(body);
      return dataset;
    } on FormatException catch (error) {
      throw ApiException(
        'The server sent data that breaks the contract: ${error.message}',
      );
    }
  }

  Future<TransitDataset> _useOfflineData(ApiException networkError) async {
    ApiException? cacheError;
    final cached = await readCache?.call();
    if (cached != null) {
      try {
        return await _parse(cached);
      } on FormatException catch (error) {
        cacheError = ApiException(
          'Saved offline data is invalid: ${error.message}',
        );
      }
    }

    if (fallback != null) {
      try {
        return await fallback!.load();
      } on ApiException catch (error) {
        throw ApiException(
          '${networkError.message}; offline data unavailable: ${error.message}',
          statusCode: networkError.statusCode,
        );
      }
    }
    if (cacheError != null) {
      throw ApiException(
        '${networkError.message}; ${cacheError.message}',
        statusCode: networkError.statusCode,
      );
    }
    throw networkError;
  }
}

/// What the rest of the app talks to.
class ApiService {
  ApiService({
    this.source,
    FinalTransitDataSource? finalSource,
    Future<String?> Function()? readCache,
    Future<void> Function(String body)? writeCache,
  }) : _finalSource = finalSource ?? _defaultFinalSource();

  final TransitDataSource? source;
  final FinalTransitDataSource _finalSource;

  Future<TransitDataset> fetchDataset() async {
    final source = this.source;
    if (source != null) return source.load();
    return transitDatasetFromFinal(await _finalSource.load());
  }

  Future<FinalTransitDataset> fetchFinalDataset() => _finalSource.load();

  static FinalTransitDataSource _defaultFinalSource() {
    return FinalAssetTransitDataSource();
  }
}
