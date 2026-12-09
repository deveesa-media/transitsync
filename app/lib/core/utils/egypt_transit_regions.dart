const String greaterCairoRegionName = 'Greater Cairo';

String? egyptGovernorateName(
  String country,
  String city, {
  String? nameAr,
  String? nameEn,
}) {
  if (country != 'EG') return null;

  final locationName = city.trim().isNotEmpty
      ? city
      : (nameAr?.trim().isNotEmpty == true ? nameAr! : nameEn ?? '');
  final normalized = locationName
      .toLowerCase()
      .replaceAll(RegExp(r'[_-]+'), ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
  return _governorateNamesByCity[normalized] ??
      _governorateNamesByCity[normalized.replaceAll(' ', '')];
}

const _governorateNamesByCity = <String, String>{
  'alexandria': 'الإسكندرية',
  'assiut': 'أسيوط',
  'asyut': 'أسيوط',
  'aswan': 'أسوان',
  'beheira': 'البحيرة',
  'beni suef': 'بني سويف',
  'abu qirqas': 'المنيا',
  'abu qorgas': 'المنيا',
  'abu qurqas': 'المنيا',
  'beni mazar': 'المنيا',
  'bani mazar': 'المنيا',
  'beni mazzar': 'المنيا',
  'بني مزار': 'المنيا',
  'cairo': 'القاهرة',
  'egypt': 'القاهرة',
  'greater cairo': 'القاهرة',
  'dakahlia': 'الدقهلية',
  'damietta': 'دمياط',
  'fayoum': 'الفيوم',
  'faiyum': 'الفيوم',
  'gharbia': 'الغربية',
  'gharbiya': 'الغربية',
  'giza': 'الجيزة',
  'ismailia': 'الإسماعيلية',
  'kafr el sheikh': 'كفر الشيخ',
  'الكوم الاحمر': 'الجيزة',
  'الكوم الأحمر': 'الجيزة',
  'luxor': 'الأقصر',
  'mansoura': 'الدقهلية',
  'menouf': 'المنوفية',
  'matrouh': 'مطروح',
  'matruh': 'مطروح',
  'maghagha': 'المنيا',
  'maghagheh': 'المنيا',
  'مغاغة': 'المنيا',
  'minya': 'المنيا',
  'minia': 'المنيا',
  'monufia': 'المنوفية',
  'menoufia': 'المنوفية',
  'ashmoun': 'المنوفية',
  'bagour': 'المنوفية',
  'quesna': 'المنوفية',
  'shebin el kom': 'المنوفية',
  'tala': 'المنوفية',
  'new valley': 'الوادي الجديد',
  'north sinai': 'شمال سيناء',
  'port said': 'بورسعيد',
  'qalyubia': 'القليوبية',
  'qalyubiya': 'القليوبية',
  'qena': 'قنا',
  'red sea': 'البحر الأحمر',
  'samalut': 'المنيا',
  'samalout': 'المنيا',
  'سمالوط': 'المنيا',
  'sharqia': 'الشرقية',
  'sharqiya': 'الشرقية',
  'shubra': 'القليوبية',
  'shubra el kheima': 'القليوبية',
  'shubra kheima': 'القليوبية',
  'الشروق': 'القاهرة',
  'برطس': 'الجيزة',
  'sohag': 'سوهاج',
  'zagazig': 'الشرقية',
  'south sinai': 'جنوب سيناء',
  'suez': 'السويس',
};

String egyptTransitCityGroup(String country, String city) {
  if (country != 'EG') return city.trim();

  final normalized = city
      .toLowerCase()
      .replaceAll(RegExp(r'\s+\d+$'), '')
      .replaceAll(RegExp(r'[_-]+'), ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
  const greaterCairoNames = {
    'cairo',
    'egypt',
    'giza',
    'shubra',
    'shubra el kheima',
    'shubra kheima',
    'القاهرة',
    'الجيزة',
    'مصر',
    'شبرا',
    'شبرا الخيمة',
  };
  return greaterCairoNames.contains(normalized)
      ? greaterCairoRegionName
      : city.trim();
}
