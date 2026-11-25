import 'dart:convert';

import '../models/local_transit_data.dart';

class SavedRouteCodec {
  static const prefix = 'TransitSync-route-v1:';

  String encode(SavedRoute route) {
    final payload = base64Url.encode(utf8.encode(jsonEncode(route.toJson())));
    return '$prefix$payload';
  }

  SavedRoute decode(String code) {
    final normalized = code.trim();
    if (!normalized.startsWith(prefix)) {
      throw const FormatException('Unsupported TransitSync route code');
    }
    try {
      final encoded = normalized.substring(prefix.length);
      final decoded = jsonDecode(
        utf8.decode(base64Url.decode(base64Url.normalize(encoded))),
      );
      if (decoded is! Map<String, dynamic>) {
        throw const FormatException(
          'TransitSync route code must contain an object',
        );
      }
      return SavedRoute.fromJson(decoded.cast<String, Object?>());
    } on FormatException {
      rethrow;
    } on TypeError {
      throw const FormatException('Invalid TransitSync route payload');
    } on ArgumentError {
      throw const FormatException('Invalid TransitSync route payload');
    }
  }
}
