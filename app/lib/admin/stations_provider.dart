import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/models/network.dart';
import '../core/providers/transit_data_provider.dart';

final adminStationsProvider = StreamProvider<List<Station>>(
  (ref) => ref.watch(firestoreTransitServiceProvider).watchPassengerStations(),
);
