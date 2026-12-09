import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

const _expectedStationCount = 412;
const _expectedTripCount = 912;
const _collection = 'transit_data';
const _documentId = 'FINAL';

Future<void> main(List<String> arguments) async {
  final options = _Options.parse(arguments);
  if (options.help) {
    _printUsage();
    return;
  }
  if (options.projectId == null || options.projectId!.trim().isEmpty) {
    stderr.writeln('Missing required --project-id.');
    _printUsage();
    exitCode = 64;
    return;
  }

  final root = File.fromUri(Platform.script).parent.parent.parent;
  final file = File('${root.path}/app/assets/data/egypt_transit_FINAL.json');
  final finalData = _readJson(file);
  _validateFinalData(finalData);

  final token = await _getAccessToken();
  final client = http.Client();
  try {
    final firestore = _FirestoreRest(
      client: client,
      projectId: options.projectId!,
      databaseId: options.databaseId,
      accessToken: token,
    );
    final exists = await firestore.documentExists(_collection, _documentId);
    stdout.writeln('Project: ${options.projectId}');
    stdout.writeln('Database: ${options.databaseId}');
    stdout.writeln('Mode: ${options.apply ? 'APPLY' : 'DRY RUN'}');
    stdout.writeln('Source file: ${file.path}');
    stdout.writeln(
      'Validated: ${_list(finalData['stations']).length} stations, '
      '${_list(finalData['trips']).length} manual trips.',
    );
    stdout.writeln(
      'Target: $_collection/$_documentId (${exists ? 'will be replaced' : 'will be created'}).',
    );
    stdout.writeln(
      'Only this single document is targeted; no other collections or '
      'documents are accessed.',
    );
    if (!options.apply) {
      stdout.writeln('Dry run only. No Firestore data was changed.');
      return;
    }

    await firestore.replaceDocument(_collection, _documentId, finalData);
    stdout.writeln('Sync complete: $_collection/$_documentId updated.');
  } finally {
    client.close();
  }
}

Map<String, dynamic> _readJson(File file) {
  if (!file.existsSync()) {
    throw FormatException('Required input file not found: ${file.path}');
  }
  final decoded = jsonDecode(file.readAsStringSync());
  if (decoded is! Map<String, dynamic>) {
    throw FormatException('Expected a JSON object in ${file.path}');
  }
  return decoded;
}

List<Map<String, dynamic>> _list(Object? value) {
  if (value is! List || value.any((item) => item is! Map<String, dynamic>)) {
    throw const FormatException('Expected a list of JSON objects.');
  }
  return value.cast<Map<String, dynamic>>();
}

void _validateFinalData(Map<String, dynamic> data) {
  final metadata = data['metadata'];
  if (metadata is! Map<String, dynamic> ||
      metadata['verified_stations'] != _expectedStationCount ||
      metadata['manual_trips'] != _expectedTripCount ||
      metadata['source'] != 'enr.gov.eg manual') {
    throw const FormatException(
      'FINAL metadata does not match expected values.',
    );
  }
  final stations = _list(data['stations']);
  final trips = _list(data['trips']);
  if (stations.length != _expectedStationCount ||
      trips.length != _expectedTripCount) {
    throw const FormatException(
      'FINAL must contain exactly 412 stations and 912 trips.',
    );
  }
  final stationIds = <String>{};
  final stationNames = <String>{};
  for (var index = 0; index < stations.length; index++) {
    final station = stations[index];
    final id = station['id'];
    final name = station['name'];
    if (id is! String ||
        id.trim().isEmpty ||
        id.contains('/') ||
        !stationIds.add(id) ||
        name is! String ||
        name.trim().isEmpty ||
        !stationNames.add(name)) {
      throw FormatException(
        'FINAL station ${index + 1} is invalid or duplicated.',
      );
    }
  }
  final tripKeys = <String>{};
  for (var index = 0; index < trips.length; index++) {
    final trip = trips[index];
    final trainNumber = trip['trainNumber'];
    final from = trip['from'];
    final to = trip['to'];
    final departure = trip['departure'];
    final arrival = trip['arrival'];
    final fares = trip['fares'];
    if (trainNumber is! num ||
        from is! String ||
        !stationNames.contains(from) ||
        to is! String ||
        !stationNames.contains(to) ||
        from == to ||
        departure is! String ||
        departure.trim().isEmpty ||
        arrival is! String ||
        arrival.trim().isEmpty ||
        trip['source'] != 'manual_enr' ||
        trip['status'] != 'verified' ||
        fares is! List ||
        fares.isEmpty ||
        fares.any(
          (fare) =>
              fare is! Map<String, dynamic> ||
              fare['price'] is! num ||
              (fare['price'] as num) <= 0,
        )) {
      throw FormatException('FINAL trip ${index + 1} is invalid.');
    }
    final key = '$trainNumber|$from|$to|$departure';
    if (!tripKeys.add(key)) {
      throw FormatException('FINAL contains duplicate trip key: $key');
    }
  }
}

Future<String> _getAccessToken() async {
  final environmentToken = Platform.environment['FIRESTORE_ACCESS_TOKEN'];
  if (environmentToken != null && environmentToken.trim().isNotEmpty) {
    return environmentToken.trim();
  }
  final result = await Process.run('gcloud', const [
    'auth',
    'application-default',
    'print-access-token',
  ], runInShell: Platform.isWindows);
  if (result.exitCode != 0) {
    throw StateError(
      'Could not obtain an access token from gcloud ADC. '
      'Run "gcloud auth application-default login" or set '
      'FIRESTORE_ACCESS_TOKEN. ${result.stderr}',
    );
  }
  final token = (result.stdout as String).trim();
  if (token.isEmpty) throw StateError('gcloud returned an empty access token.');
  return token;
}

class _Options {
  const _Options({
    required this.projectId,
    required this.databaseId,
    required this.apply,
    required this.help,
  });

  final String? projectId;
  final String databaseId;
  final bool apply;
  final bool help;

  factory _Options.parse(List<String> arguments) {
    String? projectId;
    var databaseId = '(default)';
    var apply = false;
    var help = false;
    for (var index = 0; index < arguments.length; index++) {
      final argument = arguments[index];
      if (argument == '--apply') {
        apply = true;
      } else if (argument == '--help' || argument == '-h') {
        help = true;
      } else if (argument == '--project-id' || argument == '--database-id') {
        if (index + 1 >= arguments.length) {
          throw FormatException('Missing value after $argument.');
        }
        final value = arguments[++index];
        if (argument == '--project-id') {
          projectId = value;
        } else {
          databaseId = value;
        }
      } else if (argument.startsWith('--project-id=')) {
        projectId = argument.substring('--project-id='.length);
      } else if (argument.startsWith('--database-id=')) {
        databaseId = argument.substring('--database-id='.length);
      } else {
        throw FormatException('Unknown argument: $argument');
      }
    }
    return _Options(
      projectId: projectId,
      databaseId: databaseId,
      apply: apply,
      help: help,
    );
  }
}

void _printUsage() {
  stdout.writeln(
    'Usage: dart run tool/sync_final_only.dart '
    '--project-id PROJECT_ID [--database-id (default)] [--apply]',
  );
  stdout.writeln(
    'Dry-run is the default. The script replaces only transit_data/FINAL '
    'with the validated contents of the bundled FINAL JSON.',
  );
}

class _FirestoreRest {
  _FirestoreRest({
    required this.client,
    required this.projectId,
    required this.databaseId,
    required this.accessToken,
  });

  final http.Client client;
  final String projectId;
  final String databaseId;
  final String accessToken;

  String get _documentsPath =>
      '/v1/projects/$projectId/databases/$databaseId/documents';

  Uri _uri(String path) =>
      Uri.https('firestore.googleapis.com', '$_documentsPath/$path');

  Map<String, String> get _headers => {
    'Authorization': 'Bearer $accessToken',
    'Content-Type': 'application/json',
  };

  Future<bool> documentExists(String collection, String id) async {
    final response = await client.get(
      _uri('$collection/${Uri.encodeComponent(id)}'),
      headers: _headers,
    );
    if (response.statusCode == 404) return false;
    _ensureSuccess(response, 'read $collection/$id');
    return true;
  }

  Future<void> replaceDocument(
    String collection,
    String id,
    Map<String, dynamic> data,
  ) async {
    final name = '$_documentsPath/$collection/${Uri.encodeComponent(id)}';
    final response = await client.post(
      Uri.https('firestore.googleapis.com', '$_documentsPath:commit'),
      headers: _headers,
      body: jsonEncode({
        'writes': [
          {
            'update': {
              'name': name,
              'fields': {
                for (final entry in data.entries)
                  entry.key: _encodeValue(entry.value),
              },
            },
          },
        ],
      }),
    );
    _ensureSuccess(response, 'replace $collection/$id');
  }

  void _ensureSuccess(http.Response response, String operation) {
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw HttpException(
        'Firestore could not $operation '
        '(HTTP ${response.statusCode}): ${response.body}',
      );
    }
  }
}

Map<String, dynamic> _encodeValue(Object? value) {
  if (value == null) return {'nullValue': null};
  if (value is bool) return {'booleanValue': value};
  if (value is int) return {'integerValue': value.toString()};
  if (value is num) return {'doubleValue': value};
  if (value is String) return {'stringValue': value};
  if (value is List) {
    return {
      'arrayValue': {'values': value.map(_encodeValue).toList(growable: false)},
    };
  }
  if (value is Map<String, dynamic>) {
    return {
      'mapValue': {
        'fields': {
          for (final entry in value.entries)
            entry.key: _encodeValue(entry.value),
        },
      },
    };
  }
  throw FormatException('Unsupported value type: ${value.runtimeType}');
}
