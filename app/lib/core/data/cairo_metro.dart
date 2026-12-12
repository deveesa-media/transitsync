import 'dart:math' as math;

import '../models/localized_text.dart';
import '../models/network.dart';

/// One station of the Cairo Metro: id, English name, Arabic name, governorate.
class _S {
  const _S(this.id, this.en, this.ar, this.governorateId);

  final String id;
  final String en;
  final String ar;
  final String governorateId;
}

/// A part of the metro the train drives without changing lines.
class MetroSegment {
  const MetroSegment({
    required this.lineCode,
    required this.fromId,
    required this.toId,
    required this.stops,
  });

  final String lineCode;
  final String fromId;
  final String toId;

  /// Number of stations travelled (stations passed, not counting the start).
  final int stops;
}

class MetroRoute {
  const MetroRoute(this.segments);

  final List<MetroSegment> segments;

  int get transfers => segments.length - 1;
}

/// Cairo Metro as it runs today: Line 1 (Helwan - New El-Marg), Line 2
/// (Shubra El-Kheima - El-Mounib) and Line 3 (Adly Mansour to Kit Kat, then a
/// branch to Rod El-Farag Corridor and a branch to Cairo University).
///
/// 84 stations. Station names follow the official lists; the governorate of
/// a few stations on the Cairo / Giza border is approximate.
/// Travel times are SIMULATED (see [stopMinutes] and [transferMinutes]).
abstract final class CairoMetro {
  static const double stopMinutes = 2.2;
  static const double transferMinutes = 5;

  static const _defs = <_S>[
    _S('helwan', 'Helwan', 'حلوان', 'cairo'),
    _S('ain-helwan', 'Ain Helwan', 'عين حلوان', 'cairo'),
    _S('helwan-university', 'Helwan University', 'جامعة حلوان', 'cairo'),
    _S('wadi-hof', 'Wadi Hof', 'وادي حوف', 'cairo'),
    _S('hadayek-helwan', 'Hadayek Helwan', 'حدائق حلوان', 'cairo'),
    _S('el-maasara', 'El-Maasara', 'المعصرة', 'cairo'),
    _S('tora-el-asmant', 'Tora El-Asmant', 'طرة الأسمنت', 'cairo'),
    _S('kozzika', 'Kozzika', 'كوتسيكا', 'cairo'),
    _S('tora-el-balad', 'Tora El-Balad', 'طرة البلد', 'cairo'),
    _S('sakanat-el-maadi', 'Sakanat El-Maadi', 'ثكنات المعادي', 'cairo'),
    _S('maadi', 'Maadi', 'المعادي', 'cairo'),
    _S('hadayek-el-maadi', 'Hadayek El-Maadi', 'حدائق المعادي', 'cairo'),
    _S('dar-el-salam', 'Dar El-Salam', 'دار السلام', 'cairo'),
    _S('el-zahraa', 'El-Zahraa', 'الزهراء', 'cairo'),
    _S('mar-girgis', 'Mar Girgis', 'مار جرجس', 'cairo'),
    _S('el-malek-el-saleh', 'El-Malek El-Saleh', 'الملك الصالح', 'cairo'),
    _S('sayeda-zeinab', 'Al-Sayeda Zeinab', 'السيدة زينب', 'cairo'),
    _S('saad-zaghloul', 'Saad Zaghloul', 'سعد زغلول', 'cairo'),
    _S('sadat', 'Sadat (Downtown)', 'السادات (وسط البلد)', 'cairo'),
    _S('nasser', 'Nasser', 'ناصر', 'cairo'),
    _S('orabi', 'Orabi', 'عرابي', 'cairo'),
    _S('ramses', 'Al-Shohadaa (Ramses)', 'الشهداء (رمسيس)', 'cairo'),
    _S('ghamra', 'Ghamra', 'غمرة', 'cairo'),
    _S('el-demerdash', 'El-Demerdash', 'الدمرداش', 'cairo'),
    _S('manshiet-el-sadr', 'Manshiet El-Sadr', 'منشية الصدر', 'cairo'),
    _S('kobri-el-qobba', 'Kobri El-Qobba', 'كوبري القبة', 'cairo'),
    _S('hammamat-el-qobba', 'Hammamat El-Qobba', 'حمامات القبة', 'cairo'),
    _S('saray-el-qobba', 'Saray El-Qobba', 'سراي القبة', 'cairo'),
    _S('hadayek-el-zaitoun', 'Hadayek El-Zaitoun', 'حدائق الزيتون', 'cairo'),
    _S('helmeyet-el-zaitoun', 'Helmeyet El-Zaitoun', 'حلمية الزيتون', 'cairo'),
    _S('el-matareyya', 'El-Matareyya', 'المطرية', 'cairo'),
    _S('ain-shams', 'Ain Shams', 'عين شمس', 'cairo'),
    _S('ezbet-el-nakhl', 'Ezbet El-Nakhl', 'عزبة النخل', 'cairo'),
    _S('el-marg', 'El-Marg', 'المرج', 'cairo'),
    _S('new-el-marg', 'New El-Marg', 'المرج الجديدة', 'cairo'),
    _S('shubra', 'Shubra El-Kheima', 'شبرا الخيمة', 'qalyubia'),
    _S('kolleyyet-el-zeraa', 'Kolleyyet El-Zeraa', 'كلية الزراعة', 'qalyubia'),
    _S('el-mazallat', 'El-Mazallat', 'المظلات', 'cairo'),
    _S('el-khalafawy', 'El-Khalafawy', 'الخلفاوي', 'cairo'),
    _S('st-teresa', 'St. Teresa', 'سانت تريزا', 'cairo'),
    _S('rod-el-farag', 'Rod El-Farag', 'روض الفرج', 'cairo'),
    _S('massara', 'Massara', 'مسرة', 'cairo'),
    _S('attaba', 'Attaba', 'العتبة', 'cairo'),
    _S('mohamed-naguib', 'Mohamed Naguib', 'محمد نجيب', 'cairo'),
    _S('opera', 'Opera', 'الأوبرا', 'cairo'),
    _S('dokki', 'Dokki', 'الدقي', 'giza'),
    _S('el-bohoth', 'El-Bohoth', 'البحوث', 'giza'),
    _S('cairo-university', 'Cairo University', 'جامعة القاهرة', 'giza'),
    _S('faisal', 'Faisal', 'فيصل', 'giza'),
    _S('giza', 'Giza', 'الجيزة', 'giza'),
    _S('omm-el-misryeen', 'Omm El-Misryeen', 'أم المصريين', 'giza'),
    _S('sakiat-mekki', 'Sakiat Mekki', 'ساقية مكي', 'giza'),
    _S('el-mounib', 'El-Mounib', 'المنيب', 'giza'),
    _S('adly-mansour', 'Adly Mansour', 'عدلي منصور', 'cairo'),
    _S('el-haykestep', 'El-Haykestep', 'الهايكستب', 'cairo'),
    _S('omar-ibn-el-khattab', 'Omar Ibn El-Khattab', 'عمر بن الخطاب', 'cairo'),
    _S('qobaa', 'Qobaa', 'قباء', 'cairo'),
    _S('hesham-barakat', 'Hesham Barakat', 'هشام بركات', 'cairo'),
    _S('el-nozha', 'El-Nozha', 'النزهة', 'cairo'),
    _S('el-shams-club', 'El-Shams Club', 'نادي الشمس', 'cairo'),
    _S('alf-maskan', 'Alf Maskan', 'ألف مسكن', 'cairo'),
    _S('heliopolis', 'Heliopolis Square', 'ميدان هليوبوليس', 'cairo'),
    _S('haroun', 'Haroun', 'هارون', 'cairo'),
    _S('al-ahram', 'Al-Ahram', 'الأهرام', 'cairo'),
    _S('koleyet-el-banat', 'Koleyet El-Banat', 'كلية البنات', 'cairo'),
    _S('stadium', 'Stadium', 'الاستاد', 'cairo'),
    _S('fair-zone', 'Fair Zone', 'أرض المعارض', 'cairo'),
    _S('abbassia', 'Abbassia', 'العباسية', 'cairo'),
    _S('abdou-pasha', 'Abdou Pasha', 'عبده باشا', 'cairo'),
    _S('el-geish', 'El-Geish', 'الجيش', 'cairo'),
    _S('bab-el-shaaria', 'Bab El-Shaaria', 'باب الشعرية', 'cairo'),
    _S('maspero', 'Maspero', 'ماسبيرو', 'cairo'),
    _S('safaa-hegazy', 'Safaa Hegazy', 'صفاء حجازي', 'cairo'),
    _S('kit-kat', 'Kit Kat', 'الكيت كات', 'giza'),
    _S('sudan', 'Sudan Street', 'شارع السودان', 'giza'),
    _S('imbaba', 'Imbaba', 'إمبابة', 'giza'),
    _S('el-bohy', 'El-Bohy', 'البوهي', 'giza'),
    _S('el-qawmia', 'El-Qawmia El-Arabia', 'القومية العربية', 'giza'),
    _S('ring-road', 'Ring Road', 'الطريق الدائري', 'giza'),
    _S(
      'rod-el-farag-corridor',
      'Rod El-Farag Corridor',
      'محور روض الفرج',
      'giza',
    ),
    _S('tawfikia', 'Tawfikia', 'التوفيقية', 'cairo'),
    _S('wadi-el-nile', 'Wadi El-Nile', 'وادي النيل', 'giza'),
    _S('arab-league', 'Arab League', 'جامعة الدول العربية', 'giza'),
    _S('boulak-el-dakrour', 'Boulak El-Dakrour', 'بولاق الدكرور', 'giza'),
  ];

  /// Each line is a list of branches; a branch is the stations in order.
  static const Map<String, List<List<String>>> lineBranches = {
    'M1': [
      [
        'helwan',
        'ain-helwan',
        'helwan-university',
        'wadi-hof',
        'hadayek-helwan',
        'el-maasara',
        'tora-el-asmant',
        'kozzika',
        'tora-el-balad',
        'sakanat-el-maadi',
        'maadi',
        'hadayek-el-maadi',
        'dar-el-salam',
        'el-zahraa',
        'mar-girgis',
        'el-malek-el-saleh',
        'sayeda-zeinab',
        'saad-zaghloul',
        'sadat',
        'nasser',
        'orabi',
        'ramses',
        'ghamra',
        'el-demerdash',
        'manshiet-el-sadr',
        'kobri-el-qobba',
        'hammamat-el-qobba',
        'saray-el-qobba',
        'hadayek-el-zaitoun',
        'helmeyet-el-zaitoun',
        'el-matareyya',
        'ain-shams',
        'ezbet-el-nakhl',
        'el-marg',
        'new-el-marg',
      ],
    ],
    'M2': [
      [
        'shubra',
        'kolleyyet-el-zeraa',
        'el-mazallat',
        'el-khalafawy',
        'st-teresa',
        'rod-el-farag',
        'massara',
        'ramses',
        'attaba',
        'mohamed-naguib',
        'sadat',
        'opera',
        'dokki',
        'el-bohoth',
        'cairo-university',
        'faisal',
        'giza',
        'omm-el-misryeen',
        'sakiat-mekki',
        'el-mounib',
      ],
    ],
    'M3': [
      [
        'adly-mansour',
        'el-haykestep',
        'omar-ibn-el-khattab',
        'qobaa',
        'hesham-barakat',
        'el-nozha',
        'el-shams-club',
        'alf-maskan',
        'heliopolis',
        'haroun',
        'al-ahram',
        'koleyet-el-banat',
        'stadium',
        'fair-zone',
        'abbassia',
        'abdou-pasha',
        'el-geish',
        'bab-el-shaaria',
        'attaba',
        'nasser',
        'maspero',
        'safaa-hegazy',
        'kit-kat',
      ],
      [
        'kit-kat',
        'sudan',
        'imbaba',
        'el-bohy',
        'el-qawmia',
        'ring-road',
        'rod-el-farag-corridor',
      ],
      [
        'kit-kat',
        'tawfikia',
        'wadi-el-nile',
        'arab-league',
        'boulak-el-dakrour',
        'cairo-university',
      ],
    ],
  };

  static final List<Station> stations = _buildStations();

  static final MetroNetwork network = MetroNetwork._(lineBranches);

  static List<Station> _buildStations() {
    final linesAt = <String, List<String>>{};
    lineBranches.forEach((code, branches) {
      for (final branch in branches) {
        for (final id in branch) {
          final lines = linesAt.putIfAbsent(id, () => <String>[]);
          if (!lines.contains(code)) lines.add(code);
        }
      }
    });
    return <Station>[
      for (final s in _defs)
        Station(
          id: s.id,
          governorateId: s.governorateId,
          name: LocalizedText({'en': s.en, 'ar': s.ar}),
          metroLines: linesAt[s.id] ?? const <String>[],
        ),
    ];
  }
}

/// Finds the quickest way between two metro stations, changing lines where
/// that is faster than staying on one line.
class MetroNetwork {
  MetroNetwork._(Map<String, List<List<String>>> lineBranches) {
    lineBranches.forEach((code, branches) {
      for (final branch in branches) {
        for (var i = 0; i < branch.length; i++) {
          final key = '$code|${branch[i]}';
          final neighbors = _neighbors.putIfAbsent(key, () => <String>[]);
          if (i > 0) neighbors.add(branch[i - 1]);
          if (i < branch.length - 1) neighbors.add(branch[i + 1]);
          final lines = _linesAt.putIfAbsent(branch[i], () => <String>[]);
          if (!lines.contains(code)) lines.add(code);
        }
      }
    });
  }

  final Map<String, List<String>> _neighbors = <String, List<String>>{};
  final Map<String, List<String>> _linesAt = <String, List<String>>{};

  bool contains(String stationId) => _linesAt.containsKey(stationId);

  List<String> linesAt(String stationId) =>
      _linesAt[stationId] ?? const <String>[];

  MetroRoute? route(String fromId, String toId) {
    if (fromId == toId || !contains(fromId) || !contains(toId)) return null;

    // Dijkstra over (station, line) pairs. The graph is tiny (a few hundred
    // states), so a plain scan for the next-closest state is fast enough.
    final dist = <String, double>{};
    final previous = <String, String?>{};
    final done = <String>{};

    for (final line in linesAt(fromId)) {
      dist['$fromId|$line'] = 0;
      previous['$fromId|$line'] = null;
    }

    void relax(String key, double cost, String from) {
      final known = dist[key];
      if (known == null || cost < known) {
        dist[key] = cost;
        previous[key] = from;
      }
    }

    String? goal;
    while (true) {
      String? current;
      var best = double.infinity;
      for (final entry in dist.entries) {
        if (!done.contains(entry.key) && entry.value < best) {
          best = entry.value;
          current = entry.key;
        }
      }
      if (current == null) break;
      done.add(current);

      final parts = current.split('|');
      final station = parts[0];
      final line = parts[1];
      if (station == toId) {
        goal = current;
        break;
      }
      for (final next in _neighbors['$line|$station'] ?? const <String>[]) {
        relax('$next|$line', best + CairoMetro.stopMinutes, current);
      }
      for (final other in linesAt(station)) {
        if (other != line) {
          relax('$station|$other', best + CairoMetro.transferMinutes, current);
        }
      }
    }
    if (goal == null) return null;

    final path = <String>[];
    String? node = goal;
    while (node != null) {
      path.add(node);
      node = previous[node];
    }

    final segments = <MetroSegment>[];
    String? segmentLine;
    var segmentFrom = '';
    var segmentLast = '';
    var stops = 0;
    for (final state in path.reversed) {
      final parts = state.split('|');
      final station = parts[0];
      final line = parts[1];
      if (segmentLine == null) {
        segmentLine = line;
        segmentFrom = station;
        segmentLast = station;
        stops = 0;
      } else if (line == segmentLine) {
        if (station != segmentLast) {
          stops++;
          segmentLast = station;
        }
      } else {
        segments.add(
          MetroSegment(
            lineCode: segmentLine,
            fromId: segmentFrom,
            toId: segmentLast,
            stops: stops,
          ),
        );
        segmentLine = line;
        segmentFrom = station;
        segmentLast = station;
        stops = 0;
      }
    }
    if (segmentLine != null) {
      segments.add(
        MetroSegment(
          lineCode: segmentLine,
          fromId: segmentFrom,
          toId: segmentLast,
          stops: stops,
        ),
      );
    }
    return MetroRoute(segments);
  }

  /// Quick helper for tests and UI: minutes to ride [stops] stations.
  static int rideMinutes(int stops) =>
      math.max(2, (stops * CairoMetro.stopMinutes).round());
}
