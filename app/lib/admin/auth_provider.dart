import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart' show kDebugMode;

import '../core/config/app_config.dart';

final adminAuthHttpClientProvider = Provider<http.Client>((ref) {
  final client = http.Client();
  ref.onDispose(client.close);
  return client;
});

/// The temporary credentials are accepted only in debug/test builds.
class AdminAuthNotifier extends Notifier<bool> {
  static const testEmail = 'admin@transitsync.com';
  static const testPassword = '123456';
  String? _apiToken;

  String? get apiToken => _apiToken;

  @override
  bool build() => false;

  Future<bool> signIn(
    String email,
    String password, {
    String? apiToken,
  }) async {
    final token = apiToken?.trim();
    if ((token == null || token.isEmpty) &&
        kDebugMode &&
        email.trim() == testEmail &&
        password == testPassword) {
      _apiToken = null;
      state = true;
      return true;
    }

    if (token == null || token.isEmpty) return false;
    final baseUrl = AppConfig.apiBaseUrl.isEmpty
        ? AppConfig.tripsApiBaseUrl
        : AppConfig.apiBaseUrl;
    final uri = Uri.parse(baseUrl).resolve('/api/admin/events?limit=1');
    final response = await ref
        .read(adminAuthHttpClientProvider)
        .get(
          uri,
          headers: {'Accept': 'application/json', 'Authorization': 'Bearer $token'},
        )
        .timeout(const Duration(seconds: 10));
    if (response.statusCode == 401 || response.statusCode == 403) {
      return false;
    }
    if (response.statusCode != 200) {
      throw http.ClientException(
        'Admin API returned HTTP ${response.statusCode}.',
        uri,
      );
    }
    _apiToken = token;
    state = true;
    return true;
  }

  void signOut() {
    _apiToken = null;
    state = false;
  }
}

final adminAuthProvider = NotifierProvider<AdminAuthNotifier, bool>(
  AdminAuthNotifier.new,
);
