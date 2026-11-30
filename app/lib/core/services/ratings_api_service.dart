import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/app_config.dart';
import '../models/rating_record.dart';

class RatingsApiService {
  RatingsApiService({http.Client? client, String? baseUrl})
    : _client = client ?? http.Client(),
      _ratingsUri = Uri.parse(
        baseUrl ??
            (AppConfig.apiBaseUrl.isEmpty
                ? AppConfig.tripsApiBaseUrl
                : AppConfig.apiBaseUrl),
      ).resolve('/api/ratings');

  final http.Client _client;
  final Uri _ratingsUri;

  Future<List<RatingRecord>> getRatings({String? bearerToken}) async {
    final headers = <String, String>{'Accept': 'application/json'};
    if (bearerToken != null) {
      headers['Authorization'] = 'Bearer $bearerToken';
    }
    final response = await _client
        .get(_ratingsUri, headers: headers)
        .timeout(const Duration(seconds: 20));
    if (response.statusCode != 200) {
      throw http.ClientException(
        'Ratings API returned HTTP ${response.statusCode}.',
        _ratingsUri,
      );
    }
    final decoded = jsonDecode(utf8.decode(response.bodyBytes));
    if (decoded is! Map<String, dynamic> || decoded['ratings'] is! List) {
      throw const FormatException('Invalid ratings API response.');
    }
    return (decoded['ratings'] as List)
        .map((item) {
          if (item is! Map<String, dynamic>) {
            throw const FormatException('Invalid rating record.');
          }
          return RatingRecord.fromJson(item);
        })
        .toList(growable: false);
  }
}
