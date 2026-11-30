import 'dart:async';
import 'dart:convert';

import 'package:web_socket_channel/web_socket_channel.dart';

import '../config/app_config.dart';

class PassengerScheduleLiveService {
  PassengerScheduleLiveService({String? baseUrl})
    : _baseUri = Uri.parse(
        baseUrl ??
            (AppConfig.apiBaseUrl.isEmpty
                ? AppConfig.tripsApiBaseUrl
                : AppConfig.apiBaseUrl),
      );

  final Uri _baseUri;

  Stream<int> watchChanges() async* {
    final endpoint = _baseUri.resolve('/api/schedules/events/ws');
    final socketUri = endpoint.replace(
      scheme: endpoint.scheme == 'https' ? 'wss' : 'ws',
    );
    final channel = WebSocketChannel.connect(socketUri);
    try {
      await channel.ready.timeout(const Duration(seconds: 10));
      await for (final message in channel.stream) {
        if (message is! String) {
          throw const FormatException('Invalid passenger schedule event.');
        }
        final decoded = jsonDecode(message);
        if (decoded is! Map<String, dynamic> ||
            decoded['type'] != 'schedule_changed') {
          throw const FormatException('Invalid passenger schedule event.');
        }
        yield DateTime.now().microsecondsSinceEpoch;
      }
      throw StateError('Passenger schedule live connection closed.');
    } finally {
      unawaited(channel.sink.close());
    }
  }
}
