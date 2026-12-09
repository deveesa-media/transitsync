import '../models/governorate.dart';
import '../models/localized_text.dart';

const alexandriaTransitDatasetPath = 'assets/data/alexandria_transit.json';

class PlanTripRegion {
  const PlanTripRegion({
    required this.governorate,
    required this.governorateIds,
    this.transitDatasetAssetPath,
  });

  final Governorate governorate;
  final Set<String> governorateIds;
  final String? transitDatasetAssetPath;
}

const List<PlanTripRegion> planTripRegions = [
  PlanTripRegion(
    governorate: Governorate(
      id: 'greater-cairo',
      name: LocalizedText({'en': 'Greater Cairo', 'ar': 'القاهرة الكبرى'}),
      latitude: 30.05,
      longitude: 31.25,
      hasOpenData: true,
    ),
    governorateIds: {'cairo', 'giza', 'qalyubia'},
  ),
  // Demo placeholder for verifying lazy-loading only; not official transit data.
  PlanTripRegion(
    governorate: Governorate(
      id: 'alexandria',
      name: LocalizedText({'en': 'Alexandria', 'ar': 'الإسكندرية'}),
      latitude: 31.20,
      longitude: 29.92,
      hasOpenData: true,
    ),
    governorateIds: {'alexandria'},
    transitDatasetAssetPath: alexandriaTransitDatasetPath,
  ),
  PlanTripRegion(
    governorate: Governorate(
      id: 'minya',
      name: LocalizedText({'en': 'Minya', 'ar': 'المنيا'}),
      latitude: 28.11,
      longitude: 30.75,
    ),
    governorateIds: {'minya'},
  ),
  PlanTripRegion(
    governorate: Governorate(
      id: 'assiut',
      name: LocalizedText({'en': 'Assiut', 'ar': 'أسيوط'}),
      latitude: 27.18,
      longitude: 31.18,
    ),
    governorateIds: {'assiut'},
  ),
  PlanTripRegion(
    governorate: Governorate(
      id: 'port-said',
      name: LocalizedText({'en': 'Port Said', 'ar': 'بورسعيد'}),
      latitude: 31.26,
      longitude: 32.30,
    ),
    governorateIds: {'port-said'},
  ),
  PlanTripRegion(
    governorate: Governorate(
      id: 'ismailia',
      name: LocalizedText({'en': 'Ismailia', 'ar': 'الإسماعيلية'}),
      latitude: 30.60,
      longitude: 32.27,
    ),
    governorateIds: {'ismailia'},
  ),
  PlanTripRegion(
    governorate: Governorate(
      id: 'suez',
      name: LocalizedText({'en': 'Suez', 'ar': 'السويس'}),
      latitude: 29.97,
      longitude: 32.55,
    ),
    governorateIds: {'suez'},
  ),
];

PlanTripRegion? planTripRegionById(String id) =>
    planTripRegions.where((region) => region.governorate.id == id).firstOrNull;

PlanTripRegion? planTripRegionForGovernorateId(String id) => planTripRegions
    .where((region) => region.governorateIds.contains(id))
    .firstOrNull;
