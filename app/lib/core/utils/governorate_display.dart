import 'package:flutter/widgets.dart';

import '../models/governorate.dart';
import 'arabic_normalize.dart';
import 'context_extensions.dart';

String governorateDisplayName(BuildContext context, Governorate governorate) {
  if (governorate.id == 'alexandria') {
    return context.l10n.governorateAlexandriaDemo;
  }
  return governorate.name.of(context.langCode);
}

String governorateTextDisplayName(
  BuildContext context,
  String value, {
  String? governorateId,
}) {
  if (governorateId?.toLowerCase() == 'alexandria' ||
      _isAlexandriaName(value)) {
    return context.l10n.governorateAlexandriaDemo;
  }
  return value;
}

bool _isAlexandriaName(String value) {
  final normalized = normalizeArabic(value).replaceAll(RegExp(r'\s+'), '');
  return value.trim().toLowerCase().contains('alexandria') ||
      normalized == 'الاسكندريه' ||
      normalized == 'اسكندريه';
}
