import '../models/enums.dart';
import '../models/localized_text.dart';
import '../models/network.dart';
import '../models/transit_data.dart';

class DemoTransitStation {
  const DemoTransitStation({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    required this.city,
    required this.governorateId,
    required this.latitude,
    required this.longitude,
    required this.transportType,
    required this.mode,
  });

  final String id;
  final String nameAr;
  final String nameEn;
  final String city;
  final String governorateId;
  final double latitude;
  final double longitude;
  final TransportType transportType;
  final TransitMode mode;

  Station toPlanStation() => Station(
    id: id,
    name: LocalizedText({'ar': nameAr, 'en': nameEn}),
    governorateId: governorateId,
    latitude: latitude,
    longitude: longitude,
    modes: [mode],
    source: DataSource.openData,
    isDemo: true,
  );

  TransitStation toMapStation() => TransitStation(
    id: id,
    nameAr: nameAr,
    nameEn: nameEn,
    city: city,
    country: 'EG',
    lat: latitude,
    lng: longitude,
    types: [transportType],
    source: DataSource.openData,
    isDemo: true,
  );
}

const demoTransitStations = <DemoTransitStation>[
  DemoTransitStation(
    id: 'demo-monorail-cairo-stadium',
    nameAr: 'استاد القاهرة',
    nameEn: 'Cairo Stadium',
    city: 'Cairo',
    governorateId: 'cairo',
    latitude: 30.0715785,
    longitude: 31.3176433,
    transportType: TransportType.monorail,
    mode: TransitMode.monorail,
  ),
  DemoTransitStation(
    id: 'demo-monorail-hesham-barakat',
    nameAr: 'هشام بركات',
    nameEn: 'Hesham Barakat',
    city: 'Cairo',
    governorateId: 'cairo',
    latitude: 30.063498,
    longitude: 31.3218683,
    transportType: TransportType.monorail,
    mode: TransitMode.monorail,
  ),
  DemoTransitStation(
    id: 'demo-monorail-bashtiel',
    nameAr: 'بشتيل',
    nameEn: 'Bashtiel',
    city: 'Giza',
    governorateId: 'giza',
    latitude: 30.0621246,
    longitude: 31.1872197,
    transportType: TransportType.monorail,
    mode: TransitMode.monorail,
  ),
  DemoTransitStation(
    id: 'demo-monorail-mansoriya',
    nameAr: 'المنصورية',
    nameEn: 'Mansoriya',
    city: 'Giza',
    governorateId: 'giza',
    latitude: 30.0624702,
    longitude: 31.099657,
    transportType: TransportType.monorail,
    mode: TransitMode.monorail,
  ),
  DemoTransitStation(
    id: 'demo-brt-adly-mansour',
    nameAr: 'عدلي منصور',
    nameEn: 'Adly Mansour',
    city: 'Cairo',
    governorateId: 'cairo',
    latitude: 30.1481889,
    longitude: 31.4200767,
    transportType: TransportType.brt,
    mode: TransitMode.brt,
  ),
  DemoTransitStation(
    id: 'demo-brt-mosheer-tantawy',
    nameAr: 'المشير طنطاوي',
    nameEn: 'El-Mosher Tantawy',
    city: 'Cairo',
    governorateId: 'cairo',
    latitude: 30.0147774,
    longitude: 31.4005937,
    transportType: TransportType.brt,
    mode: TransitMode.brt,
  ),
];

List<Station> withDemoPlanTripStations(Iterable<Station> stations) {
  final result = stations.toList();
  final availableModes = result.expand((station) => station.modes).toSet();
  result.addAll(
    demoTransitStations
        .where(
          (station) =>
              !availableModes.contains(station.mode) &&
              (station.mode == TransitMode.monorail ||
                  station.mode == TransitMode.brt),
        )
        .map((station) => station.toPlanStation()),
  );
  return result;
}

List<TransitStation> withDemoMapStations(Iterable<TransitStation> stations) {
  final result = stations.toList();
  final availableTypes = result.expand((station) => station.types).toSet();
  result.addAll(
    demoTransitStations
        .where(
          (station) =>
              !availableTypes.contains(station.transportType) &&
              (station.transportType == TransportType.monorail ||
                  station.transportType == TransportType.brt),
        )
        .map((station) => station.toMapStation()),
  );
  return result;
}
