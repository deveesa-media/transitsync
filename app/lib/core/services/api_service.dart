import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show AssetBundle, rootBundle;
import 'package:http/http.dart' as http;

import '../config/app_config.dart';
import '../models/transit_data.dart';

/// THE ONLY PLACE that knows where the data comes from.
///
/// Today: the file `assets/data/transit_data.json`.
/// When the backend is ready, no screen changes. Either:
///  * run with `--dart-define=API_BASE_URL=https://your-backend.example.com`, or
///  * configure [AppConfig.apiBaseUrl] centrally.
abstract final class ApiConfig {
  /// Empty = read the bundled file. A URL = call the backend.
  static const String baseUrl = AppConfig.apiBaseUrl;

  /// The backend returns the same JSON as the file (DATA_CONTRACT.md, section 9).
  static const String datasetPath = '/api/v1/transit-data';

  static const String assetPath = 'assets/data/transit_data.json';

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

/// Parses off the UI thread (on the web it simply runs inline).
Future<TransitDataset> _parse(String body) async {
  return compute(parseTransitDataset, body);
}

/// Top-level so `compute` can send it to another isolate.
TransitDataset parseTransitDataset(String body) {
  final decoded = jsonDecode(body);
  if (decoded is! Map<String, dynamic>) {
    throw const FormatException('transit data: the root must be a JSON object');
  }
  return TransitDataset.fromJson(decoded);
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
    TransitDataSource? source,
    Future<String?> Function()? readCache,
    Future<void> Function(String body)? writeCache,
  }) : _source =
           source ??
           (ApiConfig.useBackend
               ? HttpTransitDataSource(
                   readCache: readCache,
                   writeCache: writeCache,
                   fallback: AssetTransitDataSource(),
                 )
               : AssetTransitDataSource());

  final TransitDataSource _source;

  Future<TransitDataset> fetchDataset() => _source.load();
}
