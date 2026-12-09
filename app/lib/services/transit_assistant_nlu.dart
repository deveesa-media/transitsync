import '../core/data/governorate_stations.dart';
import '../core/utils/arabic_normalize.dart';

enum TransitAssistantIntent {
  nearestStation,
  lineStatus,
  fare,
  arrivalTime,
  crowd,
  vagueAmount,
  route,
  general,
}

enum TransitAssistantPreference { fastest, cheapest, fastAndCheap, greenest }

class TransitAssistantPlaceMatch {
  const TransitAssistantPlaceMatch({
    required this.name,
    required this.start,
    required this.end,
  });

  final String name;
  final int start;
  final int end;
}

abstract final class TransitAssistantNlu {
  static TransitAssistantPreference? preferenceFor(String question) {
    final normalized = normalizeArabic(question);
    final asksFast = RegExp(
      r'(?:^|\s)(?:fast|fastest|quick|quickly|speedy|rapide|rapidement|schnell\w*)(?:\s|$)|اسرع|بسرعه|سرعه|سريع',
    ).hasMatch(normalized);
    final asksCheap = RegExp(
      r'(?:^|\s)(?:cheap|cheapest|affordable|budget|bon marche|pas cher|moins cher|billig\w*|gunstig\w*)(?:\s|$)|ارخص|رخيص|اقل تكلفه|اقتصادي',
    ).hasMatch(normalized);
    final asksGreen = RegExp(
      r'(?:^|\s)(?:green|greenest|vert(?:e|s|es)?|grun\w*)(?:\s|$)',
    ).hasMatch(normalized);
    if (asksGreen) return TransitAssistantPreference.greenest;
    if (asksFast && asksCheap) return TransitAssistantPreference.fastAndCheap;
    if (asksFast) return TransitAssistantPreference.fastest;
    if (asksCheap) return TransitAssistantPreference.cheapest;
    return null;
  }

  static TransitAssistantIntent intentFor(String question) {
    final normalized = normalizeArabic(question);
    if (RegExp(r'(?:اقرب|قريب|nearest|closest).*(?:محطه|حاجه|مكان|station)')
        .hasMatch(normalized)) {
      return TransitAssistantIntent.nearestStation;
    }
    if (RegExp(
      r'(?:الخط|خط|line).*(?:شغال|واقف|متوقف|عطل|قافل|بديل|working|open|closed|running|alternative)',
    ).hasMatch(normalized)) {
      return TransitAssistantIntent.lineStatus;
    }
    if (RegExp(r'(?:زحمه|ازدحام|crowd|crowded)').hasMatch(normalized)) {
      return TransitAssistantIntent.crowd;
    }
    if (RegExp(r'(?:اجره|سعر|تكلفه|فلوس|fare|price|cost)')
        .hasMatch(normalized)) {
      return TransitAssistantIntent.fare;
    }
    if (RegExp(r'(?:هوصل|اوصل|وقت|مده|امتي|امتى|متي|arrival|how long|when)')
        .hasMatch(normalized)) {
      return TransitAssistantIntent.arrivalTime;
    }
    if (RegExp(r'^(?:كام|قد ايه|بكام|how much)$').hasMatch(normalized)) {
      return TransitAssistantIntent.vagueAmount;
    }
    if (RegExp(
          r'(?:عايز|عاوزه|وديني|اركب|اروح|ازاي|من|route|je veux aller|ich will|(?:^|\s)(?:to|from|de|a|von|nach)(?:\s|$))',
        ).hasMatch(normalized) ||
        question.contains(RegExp(r'(?:->|→|➡|[-–—])')) ||
        findPlaces(question).length >= 2) {
      return TransitAssistantIntent.route;
    }
    return TransitAssistantIntent.general;
  }

  static (String, String)? parseRoute(String question) {
    final matches = findPlaces(question);
    if (matches.length < 2) return null;

    final normalized = normalizeArabic(question);
    final hasRouteMarker = RegExp(
      r'(?:^|\s)(?:من|الي|ل|لل|الى|to|from|de|a|von|nach|رايح|اركب|وديني)(?:\s|$)|'
      r'(?:عايز\s+اروح|وانا\s+في|و\s+انا\s+في)',
    ).hasMatch(normalized);
    final isShorthand = question.contains(RegExp(r'(?:->|→|➡|[-–—]|\u060C)'));
    if (!hasRouteMarker && !isShorthand && normalized.split(' ').length > 5) {
      return null;
    }

    var origin = matches[0].name;
    var destination = matches[1].name;
    final firstPlaceEndsBeforeFrom = [
      normalized.indexOf(' من '),
      normalized.indexOf(' from '),
    ].any((index) => index >= matches[0].end);
    if (firstPlaceEndsBeforeFrom) {
      origin = matches[1].name;
      destination = matches[0].name;
    }
    return (origin, destination);
  }

  static String? singlePlace(String question) {
    final places = findPlaces(question);
    return places.length == 1 ? places.single.name : null;
  }

  static List<TransitAssistantPlaceMatch> findPlaces(String question) {
    final normalized = normalizeArabic(question);
    if (normalized.isEmpty) return const [];

    final matches = <TransitAssistantPlaceMatch>[];
    final aliases = _placeAliases.entries.toList()
      ..sort((first, second) => second.key.length.compareTo(first.key.length));
    for (final alias in aliases) {
      var offset = 0;
      while (offset < normalized.length) {
        final start = normalized.indexOf(alias.key, offset);
        if (start < 0) break;
        final end = start + alias.key.length;
        offset = end;
        if (!_hasWordBoundaries(normalized, start, end)) continue;
        if (matches.any((match) => start < match.end && end > match.start)) {
          continue;
        }
        matches.add(
          TransitAssistantPlaceMatch(name: alias.value, start: start, end: end),
        );
      }
    }
    var searchOffset = 0;
    for (final token in normalized.split(' ')) {
      final start = normalized.indexOf(token, searchOffset);
      searchOffset = start + token.length;
      if (token.length < 4 ||
          _routeWords.contains(token) ||
          matches.any(
            (match) => start < match.end && start + token.length > match.start,
          )) {
        continue;
      }
      final aliasToken = token.startsWith('ل') && token.length > 4
          ? token.substring(1)
          : token;
      for (final alias in aliases) {
        if (alias.key.contains(' ') ||
            (alias.key.length - aliasToken.length).abs() > 1 ||
            !_differsByAtMostOneCharacter(aliasToken, alias.key) ||
            matches.any((match) => match.name == alias.value)) {
          continue;
        }
        final aliasStart = start + token.length - aliasToken.length;
        matches.add(
          TransitAssistantPlaceMatch(
            name: alias.value,
            start: aliasStart,
            end: start + token.length,
          ),
        );
        break;
      }
    }
    matches.sort((first, second) => first.start.compareTo(second.start));

    final unique = <TransitAssistantPlaceMatch>[];
    for (final match in matches) {
      if (unique.every((existing) => existing.name != match.name)) {
        unique.add(match);
      }
    }
    return unique;
  }

  static bool _hasWordBoundaries(String text, int start, int end) {
    bool isWordCharacter(int index) {
      final codeUnit = text.codeUnitAt(index);
      return (codeUnit >= 0x0600 && codeUnit <= 0x06ff) ||
          (codeUnit >= 0x30 && codeUnit <= 0x39) ||
          (codeUnit >= 0x61 && codeUnit <= 0x7a);
    }

    final attachedToDestinationPreposition =
        start > 0 &&
        text.codeUnitAt(start - 1) == 'ل'.codeUnitAt(0) &&
        (start == 1 || text.codeUnitAt(start - 2) == 0x20);
    return (start == 0 ||
            !isWordCharacter(start - 1) ||
            attachedToDestinationPreposition) &&
        (end == text.length || !isWordCharacter(end));
  }

  static bool _differsByAtMostOneCharacter(String first, String second) {
    if (first == second) return true;
    if ((first.length - second.length).abs() > 1) return false;
    var firstIndex = 0;
    var secondIndex = 0;
    var differences = 0;
    while (firstIndex < first.length && secondIndex < second.length) {
      if (first.codeUnitAt(firstIndex) == second.codeUnitAt(secondIndex)) {
        firstIndex++;
        secondIndex++;
        continue;
      }
      differences++;
      if (differences > 1) return false;
      if (first.length == second.length) {
        firstIndex++;
        secondIndex++;
      } else if (first.length > second.length) {
        firstIndex++;
      } else {
        secondIndex++;
      }
    }
    if (firstIndex < first.length || secondIndex < second.length) {
      differences++;
    }
    return differences <= 1;
  }

  static const _routeWords = {
    'عايز',
    'عاوزه',
    'اروح',
    'وديني',
    'اركب',
    'ازاي',
    'من',
    'الى',
    'الي',
    'في',
    'وانا',
    'اقرب',
    'محطه',
    'حاجه',
    'كام',
    'الاجره',
    'هوصل',
    'امتى',
    'الخط',
    'شغال',
    'واقف',
    'je',
    'veux',
    'aller',
    'de',
    'a',
    'vers',
    'depuis',
    'ich',
    'will',
    'von',
    'nach',
    'rapid',
    'rapide',
    'rapidement',
    'schnell',
    'billig',
    'gunstig',
    'green',
    'vert',
    'grun',
    'cheap',
    'cheapest',
    'fast',
    'fastest',
    'bon',
    'marche',
  };

  static final Map<String, String> _placeAliases = _buildPlaceAliases();

  static Map<String, String> _buildPlaceAliases() {
    final aliases = <String, String>{};
    void add(String alias, String canonical) {
      final key = normalizeArabic(alias);
      if (key.isNotEmpty) aliases[key] = canonical;
    }

    for (final entry in governorateStations.entries) {
      add(entry.key, entry.key);
      final station = entry.value.replaceFirst(
        RegExp(r'^محطة\s*', unicode: true),
        '',
      );
      add(station, station);
    }

    const synonyms = <String, List<String>>{
      'مغاغة': ['مغاغة', 'مغاغه', 'Maghagha', 'Maghagheh'],
      'المنيا': ['المنيا', 'منيا', 'مينيا', 'Minya', 'Minia', 'El Minya'],
      'سمالوط': ['سمالوط', 'سملوط', 'Samalut', 'Samalout'],
      'مطاي': ['مطاي', 'مطاى', 'Matai', 'Matay'],
      'القاهرة': ['القاهرة', 'القاهره', 'قاهرة', 'Cairo', 'Greater Cairo'],
      'الجيزة': ['الجيزة', 'جيزة', 'جيزه', 'Giza', 'Gizeh'],
      'أسيوط': ['أسيوط', 'اسيوط', 'Assiut', 'Assiout', 'Asyut'],
      'الإسكندرية': ['الإسكندرية', 'اسكندرية', 'اسكندريه', 'Alexandria'],
      'الشهداء': ['الشهداء', 'شهداء', 'رمسيس', 'Ramses', 'Shuhada', 'Shohadaa'],
      'شبرا الخيمة': [
        'شبرا الخيمة',
        'شبرا الخيمه',
        'Shubra El Kheima',
        'Shubra Al Kheima',
      ],
      'مصر الجديدة': ['مصر الجديدة', 'مصر الجديده', 'Heliopolis'],
      'جامعة القاهرة': ['جامعة القاهرة', 'جامعه القاهره', 'Cairo University'],
      'العتبة': ['العتبة', 'العتبه', 'Attaba'],
      'السادات': ['السادات', 'Sadat'],
    };
    for (final entry in synonyms.entries) {
      for (final alias in entry.value) {
        add(alias, entry.key);
      }
    }
    return Map.unmodifiable(aliases);
  }
}
