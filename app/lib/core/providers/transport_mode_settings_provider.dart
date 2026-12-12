import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/transport_mode_settings_service.dart';
import '../models/transport_mode_settings.dart';
import '../models/transit_data.dart';
import 'firestore_fares_provider.dart';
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
    StreamProvider<List<TransportModeSettings>>((ref) {
      return logTransitFareStream(
        ref.watch(firestoreTransitServiceProvider).watchFares().map((fares) {
          final trainFares = fares.where((fare) => fare.mode == 'train');
          double? lowestFare;
          DateTime? latestUpdate;
          for (final fare in trainFares) {
            if (lowestFare == null || fare.price < lowestFare) {
              lowestFare = fare.price;
            }
            final updatedAt =
                fare.updatedAt ?? fare.lastUpdated ?? fare.fareDate;
            if (updatedAt != null &&
                (latestUpdate == null || updatedAt.isAfter(latestUpdate))) {
              latestUpdate = updatedAt;
            }
          }
          return [
            TransportModeSettings(
              transportType: TransportType.train,
              priceEgp: lowestFare,
              lastUpdated: latestUpdate,
            ),
          ];
        }),
      );
    }, retry: (_, _) => null);
