import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/transport_mode_settings_service.dart';
import '../models/transport_mode_settings.dart';
import '../models/transit_data.dart';
import 'transit_data_provider.dart';

final transportModeSettingsSourceProvider =
    Provider<TransportModeSettingsSource>(
      (ref) => FirestoreTransportModeSettingsService(),
    );

final transportModeSettingsProvider =
    StreamProvider<List<TransportModeSettings>>(
      (ref) => ref.watch(transportModeSettingsSourceProvider).watchSettings(),
      retry: (_, _) => null,
    );

final passengerTransportModeSettingsProvider =
    FutureProvider<List<TransportModeSettings>>((ref) async {
      final finalData = await ref.watch(apiServiceProvider).fetchFinalDataset();
      var lowestFare = double.infinity;
      DateTime? latestUpdate;

      for (final trip in finalData.trips) {
        final fares = trip['fares'];
        if (fares is List) {
          for (final fare in fares) {
            if (fare is! Map<String, dynamic>) continue;
            final price = fare['price'];
            if (price is num && price.isFinite && price > 0) {
              if (price < lowestFare) lowestFare = price.toDouble();
            }
          }
        }
        final lastUpdated = trip['lastUpdated'];
        final parsedUpdate = lastUpdated is String
            ? DateTime.tryParse(lastUpdated)
            : null;
        if (parsedUpdate != null &&
            (latestUpdate == null || parsedUpdate.isAfter(latestUpdate))) {
          latestUpdate = parsedUpdate;
        }
      }

      return [
        TransportModeSettings(
          transportType: TransportType.train,
          priceEgp: lowestFare.isFinite ? lowestFare : null,
          lastUpdated: latestUpdate,
        ),
      ];
    }, retry: (_, _) => null);
