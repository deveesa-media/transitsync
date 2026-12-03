import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'admin_data_service.dart';
import 'auth_provider.dart';

final adminDataServiceProvider = Provider<AdminDataService>(
  (ref) => AdminDataService(client: ref.watch(adminAuthHttpClientProvider)),
);

final adminBackendFaresProvider =
    FutureProvider.autoDispose<List<AdminFare>>((ref) {
      ref.watch(adminAuthProvider);
      final token = ref.read(adminAuthProvider.notifier).apiToken;
      if (token == null || token.isEmpty) {
        throw const AdminDataException(
          'admin_backend_token_required',
        );
      }
      return ref.watch(adminDataServiceProvider).getFares(token);
    });

final adminBackendSchedulesProvider =
    FutureProvider.autoDispose<List<AdminSchedule>>((ref) {
      ref.watch(adminAuthProvider);
      final token = ref.read(adminAuthProvider.notifier).apiToken;
      if (token == null || token.isEmpty) {
        throw const AdminDataException(
          'admin_backend_token_required',
        );
      }
      return ref.watch(adminDataServiceProvider).getSchedules(token);
    });

final adminBackendStationsProvider =
    FutureProvider.autoDispose<List<AdminStation>>((ref) {
      ref.watch(adminAuthProvider);
      final token = ref.read(adminAuthProvider.notifier).apiToken;
      if (token == null || token.isEmpty) {
        throw const AdminDataException(
          'admin_backend_token_required',
        );
      }
      return ref.watch(adminDataServiceProvider).getStations(token);
    });
