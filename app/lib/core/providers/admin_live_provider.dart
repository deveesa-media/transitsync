import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../admin/admin_live_service.dart';
import '../../admin/auth_provider.dart';

final adminLiveServerConfiguredProvider = Provider<bool>((ref) {
  ref.watch(adminAuthProvider);
  return ref.read(adminAuthProvider.notifier).apiToken?.trim().isNotEmpty ??
      false;
});

final adminLiveServiceProvider = Provider<AdminLiveService>((ref) {
  return AdminLiveService(httpClient: ref.watch(adminAuthHttpClientProvider));
});

final adminLiveEventsProvider = StreamProvider<List<AdminLiveEvent>>(
  (ref) {
    ref.watch(adminAuthProvider);
    final token = ref.read(adminAuthProvider.notifier).apiToken;
    if (token == null) {
      return Stream.error(
        const AdminApiException(
          'Admin API token is required.',
          statusCode: 401,
        ),
      );
    }
    return ref.watch(adminLiveServiceProvider).watchEvents(token);
  },
  retry: (_, error) {
    if (error is FormatException ||
        (error is AdminApiException &&
            error.statusCode != null &&
            error.statusCode! < 500)) {
      return null;
    }
    return const Duration(seconds: 1);
  },
);

final adminAiReportsProvider = FutureProvider<List<AdminAiReport>>((ref) {
  ref.watch(adminAuthProvider);
  final token = ref.read(adminAuthProvider.notifier).apiToken;
  if (token == null) {
    throw const AdminApiException('Admin API token is required.');
  }
  return ref.watch(adminLiveServiceProvider).getAiReports(token);
}, retry: (_, _) => null);
