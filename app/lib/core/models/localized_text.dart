import 'package:flutter/foundation.dart';

final _arabicLetters = RegExp(r'[\u0600-\u06ff]');
final _latinLetters = RegExp(r'[A-Za-z]');

const _arabicToLatin = <int, String>{
  0x0621: '',
  0x0622: 'aa',
  0x0623: 'a',
  0x0624: 'w',
  0x0625: 'i',
  0x0626: 'y',
  0x0627: 'a',
  0x0628: 'b',
  0x0629: 'a',
  0x062a: 't',
  0x062b: 'th',
  0x062c: 'g',
  0x062d: 'h',
  0x062e: 'kh',
  0x062f: 'd',
  0x0630: 'dh',
  0x0631: 'r',
  0x0632: 'z',
  0x0633: 's',
  0x0634: 'sh',
  0x0635: 's',
  0x0636: 'd',
  0x0637: 't',
  0x0638: 'z',
  0x0639: 'a',
  0x063a: 'gh',
  0x0641: 'f',
  0x0642: 'q',
  0x0643: 'k',
  0x0644: 'l',
  0x0645: 'm',
  0x0646: 'n',
  0x0647: 'h',
  0x0648: 'u',
  0x0649: 'a',
  0x064a: 'i',
  0x0640: '',
  0x0660: '0',
  0x0661: '1',
  0x0662: '2',
  0x0663: '3',
  0x0664: '4',
  0x0665: '5',
  0x0666: '6',
  0x0667: '7',
  0x0668: '8',
  0x0669: '9',
};

const _latinToArabic = <String, String>{
  'sh': 'ش',
  'kh': 'خ',
  'gh': 'غ',
  'th': 'ث',
  'dh': 'ذ',
  'ch': 'تش',
  'ph': 'ف',
  'a': 'ا',
  'b': 'ب',
  'c': 'ك',
  'd': 'د',
  'e': 'ي',
  'f': 'ف',
  'g': 'ج',
  'h': 'ه',
  'i': 'ي',
  'j': 'ج',
  'k': 'ك',
  'l': 'ل',
  'm': 'م',
  'n': 'ن',
  'o': 'و',
  'p': 'ب',
  'q': 'ق',
  'r': 'ر',
  's': 'س',
  't': 'ت',
  'u': 'و',
  'v': 'ف',
  'w': 'و',
  'x': 'كس',
  'y': 'ي',
  'z': 'ز',
};

const _translatedArabicTerms = <String, String>{
  'محطة قطار': 'Railway Station',
  'محطه قطار': 'Railway Station',
  'محطة مترو': 'Metro Station',
  'محطه مترو': 'Metro Station',
  'موقف حافلات': 'Bus Stop',
  'موقف أتوبيس': 'Bus Stop',
  'موقف اتوبيس': 'Bus Stop',
  'معدية': 'Ferry',
  'أتوبيس': 'Bus',
  'اتوبيس': 'Bus',
  'محطة': 'Station',
  'محطه': 'Station',
  'موقف': 'Stop',
  'شارع': 'Street',
  'طريق': 'Road',
  'ميدان': 'Square',
  'مترو': 'Metro',
};

const _knownStationNamesEnglish = <String, String>{
  'القاهرة': 'Cairo',
  'الجيزة': 'Giza',
  'الإسكندرية': 'Alexandria',
  'الاسكندرية': 'Alexandria',
  'حلوان': 'Helwan',
  'الخط الأول': 'Line 1',
  'المرج الجديدة': 'El Marg El Gedida',
  'ابو قرقاص': 'Abu Qirqas',
  'أبو قرقاص': 'Abu Qirqas',
  'دير مواس': 'Deir Mawas',
  'الروضة': 'El Rawda',
  'ملوي': 'Mallawi',
  'مغاغه': 'Maghagha',
  'الجيزه': 'Giza',
  'القاهره': 'Cairo',
  'شبرا الخيمة': 'Shubra El-Kheima',
  'المنيب': 'El-Moneeb',
  'عدلي منصور': 'Adly Mansour',
  'جامعة القاهرة': 'Cairo University',
  'العاصمة الإدارية': 'New Administrative Capital',
  'العاشر من رمضان': '10th of Ramadan',
  'مدينة نصر': 'Nasr City',
  'أكتوبر': '6th of October',
  'وادي النيل': 'Wadi El Nile',
  'المنيا': 'Minya',
  'منيا': 'Minya',
  'مغاغة': 'Maghagha',
  'سمالوط': 'Samalut',
  'مطاي': 'Matai',
  'مطاى': 'Matai',
  'بورسعيد': 'Port Said',
  'بورفؤاد': 'Port Fouad',
  'إمبابة': 'Imbaba',
  'امبابة': 'Imbaba',
  'السودان': 'Sudan',
  'سودان': 'Sudan',
  'الطريق الدائري': 'Ring Road',
  'البوهي': 'Al-Bohy',
  'الكومية': 'Al-Kawmeiah',
};

const _knownStationNamesArabic = <String, String>{
  'cairo': 'القاهرة',
  'giza': 'الجيزة',
  'alexandria': 'الإسكندرية',
  'minya': 'المنيا',
  'maghagha': 'مغاغة',
  'samalut': 'سمالوط',
  'matai': 'مطاي',
  'beni suef': 'بني سويف',
  'port said': 'بورسعيد',
  'port fouad': 'بورفؤاد',
  'imbaba': 'إمبابة',
  'sudan': 'السودان',
  'ring road': 'الطريق الدائري',
  'al-bohy': 'البوهي',
  'al-kawmeiah': 'الكومية',
};

const _translatedEnglishTerms = <String, String>{
  'railway station': 'محطة قطار',
  'metro station': 'محطة مترو',
  'bus stop': 'موقف حافلات',
  'ferry': 'معدية',
  'station': 'محطة',
  'stop': 'موقف',
  'street': 'شارع',
  'road': 'طريق',
  'square': 'ميدان',
  'metro': 'مترو',
  'bus': 'أتوبيس',
};

/// A name that exists in several languages (for example a station).
/// Falls back to the best available script and transliterates when needed.
@immutable
class LocalizedText {
  const LocalizedText(this.values);

  factory LocalizedText.fromJson(Map<String, dynamic> json) {
    return LocalizedText(
      json.map((key, value) => MapEntry(key, value as String)),
    );
  }

  final Map<String, String> values;

  String of(String languageCode) {
    final requested = values[languageCode];
    if (requested != null &&
        requested.trim().isNotEmpty &&
        (languageCode == 'ar'
            ? _arabicLetters.hasMatch(requested)
            : _latinLetters.hasMatch(requested))) {
      return requested;
    }

    final matchingScript = values.values.where(
      (value) =>
          value.trim().isNotEmpty &&
          (languageCode == 'ar'
              ? _arabicLetters.hasMatch(value)
              : _latinLetters.hasMatch(value)),
    );
    if (matchingScript.isNotEmpty) return matchingScript.first;

    final fallback = values['en']?.trim().isNotEmpty == true
        ? values['en']!
        : values['ar']?.trim().isNotEmpty == true
        ? values['ar']!
        : values.values.first;
    return languageCode == 'ar' ? _toArabic(fallback) : _toLatin(fallback);
  }

  static String _toLatin(String value) {
    var localized = value;
    for (final entry in _knownStationNamesEnglish.entries) {
      localized = localized.replaceAll(entry.key, entry.value);
    }
    for (final entry in _translatedArabicTerms.entries) {
      localized = localized.replaceAll(entry.key, entry.value);
    }
    return localized.runes
        .map(
          (rune) =>
              _arabicToLatin[rune] ??
              (rune >= 0x064b && rune <= 0x065f
                  ? ''
                  : String.fromCharCode(rune)),
        )
        .join()
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  static String _toArabic(String value) {
    var localized = value.toLowerCase();
    for (final entry in _knownStationNamesArabic.entries) {
      localized = localized.replaceAll(entry.key, entry.value);
    }
    for (final entry in _translatedEnglishTerms.entries) {
      localized = localized.replaceAll(entry.key, entry.value);
    }
    final keys = _latinToArabic.keys.toList()
      ..sort((first, second) => second.length.compareTo(first.length));
    final output = StringBuffer();
    for (var index = 0; index < localized.length;) {
      String? match;
      for (final key in keys) {
        if (localized.startsWith(key, index)) {
          match = key;
          break;
        }
      }
      if (match == null) {
        output.write(localized[index]);
        index++;
      } else {
        output.write(_latinToArabic[match]);
        index += match.length;
      }
    }
    return output.toString().replaceAll(RegExp(r'\s+'), ' ').trim();
  }
}
