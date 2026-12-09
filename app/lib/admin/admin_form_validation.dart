import '../core/utils/context_extensions.dart';
import 'admin_transit_catalog.dart';

String localizeAdminFormError(AppLocalizations l10n, String error) {
  return switch (error) {
    'اسم المحطة مطلوب' => l10n.adminStationNameRequired,
    'وسيلة النقل غير صحيحة' => l10n.adminTransportModeInvalid,
    'المدينة غير صحيحة' => l10n.adminCityInvalid,
    'المصدر غير صحيح' => l10n.adminSourceInvalid,
    'Lat must be in Egypt 22-32' => l10n.adminLatitudeInvalid,
    'Lng must be in Egypt 24-36' => l10n.adminLongitudeInvalid,
    'أدخل خط العرض والطول معًا' ||
    'أدخل خط العرض والطول معاً' => l10n.adminCoordinatesBothRequired,
    'اختر محطتي البداية والنهاية' => l10n.adminFareSelectStations,
    'لا يمكن أن تكون محطتا البداية والنهاية متطابقتين' =>
      l10n.adminFareDifferentStations,
    'السعر يجب أن يكون أكبر من 0 وحتى 1000' => l10n.adminFarePriceRange,
    'صيغة التاريخ غير صحيحة (YYYY-MM-DD)' => l10n.adminFareDateInvalid,
    _ => error,
  };
}

List<String> validateAdminStation({
  required String nameAr,
  required String nameEn,
  required String mode,
  required String city,
  required String lat,
  required String lng,
  required String source,
}) {
  final errors = <String>[];
  if (nameAr.trim().isEmpty || nameEn.trim().isEmpty) {
    errors.add('اسم المحطة مطلوب');
  }
  if (!adminTransportModes.contains(mode)) {
    errors.add('وسيلة النقل غير صحيحة');
  }
  if (!adminCities.contains(city)) errors.add('المدينة غير صحيحة');
  if (!adminSources.contains(source)) errors.add('المصدر غير صحيح');

  final latitude = lat.trim().isEmpty ? null : double.tryParse(lat.trim());
  final longitude = lng.trim().isEmpty ? null : double.tryParse(lng.trim());
  if (lat.trim().isNotEmpty &&
      (latitude == null ||
          !latitude.isFinite ||
          latitude < 22 ||
          latitude > 32)) {
    errors.add('Lat must be in Egypt 22-32');
  }
  if (lng.trim().isNotEmpty &&
      (longitude == null ||
          !longitude.isFinite ||
          longitude < 24 ||
          longitude > 36)) {
    errors.add('Lng must be in Egypt 24-36');
  }
  if ((latitude == null) != (longitude == null)) {
    errors.add('أدخل خط العرض والطول معًا');
  }
  return errors;
}

String? validateAdminFare({
  required String fromId,
  required String toId,
  required String priceText,
}) {
  if (fromId.isEmpty || toId.isEmpty) return 'اختر محطتي البداية والنهاية';
  if (fromId == toId) return 'لا يمكن أن تكون محطتا البداية والنهاية متطابقتين';
  final price = double.tryParse(priceText.trim());
  if (price == null || !price.isFinite || price <= 0 || price > 1000) {
    return 'السعر يجب أن يكون أكبر من 0 وحتى 1000';
  }
  return null;
}
