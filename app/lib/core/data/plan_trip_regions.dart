import '../models/governorate.dart';
import '../models/localized_text.dart';

class PlanTripRegion {
  const PlanTripRegion({
    required this.governorate,
    required this.governorateIds,
  });

  final Governorate governorate;
  final Set<String> governorateIds;
}

const List<PlanTripRegion> planTripRegions = [
  PlanTripRegion(
    governorate: Governorate(
      id: 'greater-cairo',
      name: LocalizedText({
        'en': 'Greater Cairo',
        'ar': 'القاهرة الكبرى',
        'de': 'Großraum Kairo',
        'es': 'Gran Cairo',
        'fr': 'Grand Caire',
        'it': 'Grande Cairo',
      }),
      latitude: 30.05,
      longitude: 31.25,
      hasOpenData: true,
    ),
    governorateIds: {'cairo', 'giza', 'qalyubia'},
  ),
  PlanTripRegion(
    governorate: Governorate(
      id: 'alexandria',
      name: LocalizedText({
        'en': 'Alexandria',
        'ar': 'الإسكندرية',
        'de': 'Alexandria',
        'es': 'Alejandría',
        'fr': 'Alexandrie',
        'it': 'Alessandria',
      }),
      latitude: 31.20,
      longitude: 29.92,
      hasOpenData: true,
    ),
    governorateIds: {'alexandria'},
  ),
  PlanTripRegion(
    governorate: Governorate(
      id: 'minya',
      name: LocalizedText({
        'en': 'Minya',
        'ar': 'المنيا',
        'de': 'Minya',
        'es': 'Minia',
        'fr': 'Minya',
        'it': 'Minya',
      }),
      latitude: 28.11,
      longitude: 30.75,
    ),
    governorateIds: {'minya'},
  ),
  PlanTripRegion(
    governorate: Governorate(
      id: 'assiut',
      name: LocalizedText({
        'en': 'Assiut',
        'ar': 'أسيوط',
        'de': 'Asyut',
        'es': 'Asiut',
        'fr': 'Assiout',
        'it': 'Asyut',
      }),
      latitude: 27.18,
      longitude: 31.18,
    ),
    governorateIds: {'assiut'},
  ),
  PlanTripRegion(
    governorate: Governorate(
      id: 'port-said',
      name: LocalizedText({
        'en': 'Port Said',
        'ar': 'بورسعيد',
        'de': 'Port Said',
        'es': 'Puerto Saíd',
        'fr': 'Port-Saïd',
        'it': 'Port Said',
      }),
      latitude: 31.26,
      longitude: 32.30,
    ),
    governorateIds: {'port-said'},
  ),
  PlanTripRegion(
    governorate: Governorate(
      id: 'ismailia',
      name: LocalizedText({
        'en': 'Ismailia',
        'ar': 'الإسماعيلية',
        'de': 'Ismailia',
        'es': 'Ismailia',
        'fr': 'Ismaïlia',
        'it': 'Ismailia',
      }),
      latitude: 30.60,
      longitude: 32.27,
    ),
    governorateIds: {'ismailia'},
  ),
  PlanTripRegion(
    governorate: Governorate(
      id: 'suez',
      name: LocalizedText({
        'en': 'Suez',
        'ar': 'السويس',
        'de': 'Suez',
        'es': 'Suez',
        'fr': 'Suez',
        'it': 'Suez',
      }),
      latitude: 29.97,
      longitude: 32.55,
    ),
    governorateIds: {'suez'},
  ),
];

PlanTripRegion? planTripRegionById(String id) => planTripRegions
    .where((region) => region.governorate.id == id)
    .firstOrNull;

PlanTripRegion? planTripRegionForGovernorateId(String id) =>
    planTripRegions
        .where((region) => region.governorateIds.contains(id))
        .firstOrNull;
