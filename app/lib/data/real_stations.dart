/// Cairo Metro station names and line membership from the bundled Cairo Metro
/// GTFS by Transport for Cairo and OpenStreetMap contributors.
/// GTFS: CC BY-NC 4.0. OpenStreetMap: ODbL 1.0.
class RealMetroLine {
  const RealMetroLine({required this.id, required this.name});

  final String id;
  final String name;
}

class RealMetroStation {
  const RealMetroStation({
    required this.id,
    required this.name,
    required this.lineId,
  });

  factory RealMetroStation.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final name = json['name'];
    final lineId = json['lineId'];
    if (id is! String || name is! String || lineId is! String) {
      throw const FormatException('Invalid saved Cairo Metro station');
    }
    return RealMetroStation(id: id, name: name, lineId: lineId);
  }

  final String id;
  final String name;
  final String lineId;

  RealMetroStation copyWith({String? name, String? lineId}) => RealMetroStation(
    id: id,
    name: name ?? this.name,
    lineId: lineId ?? this.lineId,
  );

  Map<String, String> toJson() => {'id': id, 'name': name, 'lineId': lineId};
}

const realMetroLines = <RealMetroLine>[
  RealMetroLine(id: 'm1', name: 'Line 1 · Helwan – New El-Marg'),
  RealMetroLine(id: 'm2', name: 'Line 2 · Shubra El-Kheima – El-Mounib'),
  RealMetroLine(
    id: 'm3',
    name: 'Line 3 · Adly Mansour – Kit Kat / Rod El-Farag',
  ),
];

const realCairoMetroStations = <RealMetroStation>[
  RealMetroStation(id: 'm1-eg-metro-helwan', name: 'Helwan', lineId: 'm1'),
  RealMetroStation(
    id: 'm1-eg-metro-ain-helwan',
    name: 'Ain Helwan',
    lineId: 'm1',
  ),
  RealMetroStation(
    id: 'm1-eg-metro-helwan-university',
    name: 'Helwan University',
    lineId: 'm1',
  ),
  RealMetroStation(id: 'm1-eg-metro-wadi-hof', name: 'Wadi Hof', lineId: 'm1'),
  RealMetroStation(
    id: 'm1-eg-metro-hadayek-helwan',
    name: 'Hadayek Helwan',
    lineId: 'm1',
  ),
  RealMetroStation(
    id: 'm1-eg-metro-el-maasara',
    name: 'El-Maasara',
    lineId: 'm1',
  ),
  RealMetroStation(
    id: 'm1-eg-metro-tora-el-asmant',
    name: 'Tora El-Asmant',
    lineId: 'm1',
  ),
  RealMetroStation(id: 'm1-eg-metro-kozzika', name: 'Kozzika', lineId: 'm1'),
  RealMetroStation(
    id: 'm1-eg-metro-tora-el-balad',
    name: 'Tora El-Balad',
    lineId: 'm1',
  ),
  RealMetroStation(
    id: 'm1-eg-metro-sakanat-el-maadi',
    name: 'Sakanat El-Maadi',
    lineId: 'm1',
  ),
  RealMetroStation(id: 'm1-eg-metro-maadi', name: 'Maadi', lineId: 'm1'),
  RealMetroStation(
    id: 'm1-eg-metro-hadayek-el-maadi',
    name: 'Hadayek El-Maadi',
    lineId: 'm1',
  ),
  RealMetroStation(
    id: 'm1-eg-metro-dar-el-salam',
    name: 'Dar El-Salam',
    lineId: 'm1',
  ),
  RealMetroStation(
    id: 'm1-eg-metro-el-zahraa',
    name: 'El-Zahraa',
    lineId: 'm1',
  ),
  RealMetroStation(
    id: 'm1-eg-metro-mar-girgis',
    name: 'Mar Girgis',
    lineId: 'm1',
  ),
  RealMetroStation(
    id: 'm1-eg-metro-el-malek-el-saleh',
    name: 'El-Malek El-Saleh',
    lineId: 'm1',
  ),
  RealMetroStation(
    id: 'm1-eg-metro-sayeda-zeinab',
    name: 'Al-Sayeda Zeinab',
    lineId: 'm1',
  ),
  RealMetroStation(
    id: 'm1-eg-metro-saad-zaghloul',
    name: 'Saad Zaghloul',
    lineId: 'm1',
  ),
  RealMetroStation(id: 'm1-eg-metro-sadat', name: 'Sadat', lineId: 'm1'),
  RealMetroStation(id: 'm1-eg-metro-nasser', name: 'Nasser', lineId: 'm1'),
  RealMetroStation(id: 'm1-eg-metro-orabi', name: 'Orabi', lineId: 'm1'),
  RealMetroStation(
    id: 'm1-eg-metro-ramses',
    name: 'El-Shohadaa (Ramses)',
    lineId: 'm1',
  ),
  RealMetroStation(id: 'm1-eg-metro-ghamra', name: 'Ghamra', lineId: 'm1'),
  RealMetroStation(
    id: 'm1-eg-metro-el-demerdash',
    name: 'El-Demerdash',
    lineId: 'm1',
  ),
  RealMetroStation(
    id: 'm1-eg-metro-manshiet-el-sadr',
    name: 'Manshiet El-Sadr',
    lineId: 'm1',
  ),
  RealMetroStation(
    id: 'm1-eg-metro-kobri-el-qobba',
    name: 'Kobri El-Qobba',
    lineId: 'm1',
  ),
  RealMetroStation(
    id: 'm1-eg-metro-hammamat-el-qobba',
    name: 'Hammamat El-Qobba',
    lineId: 'm1',
  ),
  RealMetroStation(
    id: 'm1-eg-metro-saray-el-qobba',
    name: 'Saray El-Qobba',
    lineId: 'm1',
  ),
  RealMetroStation(
    id: 'm1-eg-metro-hadayek-el-zaitoun',
    name: 'Hadayek El-Zaitoun',
    lineId: 'm1',
  ),
  RealMetroStation(
    id: 'm1-eg-metro-helmeyet-el-zaitoun',
    name: 'Helmeyet El-Zaitoun',
    lineId: 'm1',
  ),
  RealMetroStation(
    id: 'm1-eg-metro-el-matareyya',
    name: 'El-Matareyya',
    lineId: 'm1',
  ),
  RealMetroStation(
    id: 'm1-eg-metro-ain-shams',
    name: 'Ain Shams',
    lineId: 'm1',
  ),
  RealMetroStation(
    id: 'm1-eg-metro-ezbet-el-nakhl',
    name: 'Ezbet El-Nakhl',
    lineId: 'm1',
  ),
  RealMetroStation(id: 'm1-eg-metro-el-marg', name: 'El-Marg', lineId: 'm1'),
  RealMetroStation(
    id: 'm1-eg-metro-new-el-marg',
    name: 'New El-Marg',
    lineId: 'm1',
  ),
  RealMetroStation(
    id: 'm2-eg-metro-shubra',
    name: 'Shubra El-Kheima',
    lineId: 'm2',
  ),
  RealMetroStation(
    id: 'm2-eg-metro-kolleyyet-el-zeraa',
    name: 'Kolleyyet El-Zeraa',
    lineId: 'm2',
  ),
  RealMetroStation(
    id: 'm2-eg-metro-el-mazallat',
    name: 'El-Mazallat',
    lineId: 'm2',
  ),
  RealMetroStation(
    id: 'm2-eg-metro-el-khalafawy',
    name: 'El-Khalafawy',
    lineId: 'm2',
  ),
  RealMetroStation(
    id: 'm2-eg-metro-st-teresa',
    name: 'St. Teresa',
    lineId: 'm2',
  ),
  RealMetroStation(
    id: 'm2-eg-metro-rod-el-farag',
    name: 'Rod El-Farag',
    lineId: 'm2',
  ),
  RealMetroStation(id: 'm2-eg-metro-massara', name: 'Massara', lineId: 'm2'),
  RealMetroStation(
    id: 'm2-eg-metro-ramses',
    name: 'El-Shohadaa (Ramses)',
    lineId: 'm2',
  ),
  RealMetroStation(id: 'm2-eg-metro-attaba', name: 'Attaba', lineId: 'm2'),
  RealMetroStation(
    id: 'm2-eg-metro-mohamed-naguib',
    name: 'Mohamed Naguib',
    lineId: 'm2',
  ),
  RealMetroStation(id: 'm2-eg-metro-sadat', name: 'Sadat', lineId: 'm2'),
  RealMetroStation(id: 'm2-eg-metro-opera', name: 'Opera', lineId: 'm2'),
  RealMetroStation(id: 'm2-eg-metro-dokki', name: 'Dokki', lineId: 'm2'),
  RealMetroStation(
    id: 'm2-eg-metro-el-bohoth',
    name: 'El-Bohoth',
    lineId: 'm2',
  ),
  RealMetroStation(
    id: 'm2-eg-metro-cairo-university',
    name: 'Cairo University',
    lineId: 'm2',
  ),
  RealMetroStation(id: 'm2-eg-metro-faisal', name: 'Faisal', lineId: 'm2'),
  RealMetroStation(id: 'm2-eg-metro-giza', name: 'Giza', lineId: 'm2'),
  RealMetroStation(
    id: 'm2-eg-metro-omm-el-misryeen',
    name: 'Omm El-Misryeen',
    lineId: 'm2',
  ),
  RealMetroStation(
    id: 'm2-eg-metro-sakiat-mekki',
    name: 'Sakiat Mekki',
    lineId: 'm2',
  ),
  RealMetroStation(
    id: 'm2-eg-metro-el-mounib',
    name: 'El-Mounib',
    lineId: 'm2',
  ),
  RealMetroStation(
    id: 'm3-osm-n7559190648',
    name: 'Adly Mansour',
    lineId: 'm3',
  ),
  RealMetroStation(
    id: 'm3-osm-n7559190660',
    name: 'El Haykestep',
    lineId: 'm3',
  ),
  RealMetroStation(
    id: 'm3-osm-n7559190666',
    name: 'Omar Ebn Elkhatab',
    lineId: 'm3',
  ),
  RealMetroStation(id: 'm3-osm-n7559190674', name: 'Qubaa', lineId: 'm3'),
  RealMetroStation(
    id: 'm3-osm-n7559190677',
    name: 'Hesham Barakat',
    lineId: 'm3',
  ),
  RealMetroStation(id: 'm3-osm-n7559205785', name: 'El Nozha', lineId: 'm3'),
  RealMetroStation(
    id: 'm3-osm-n7302135245',
    name: 'El Shams Club',
    lineId: 'm3',
  ),
  RealMetroStation(id: 'm3-osm-n7302135247', name: 'Alf Maskan', lineId: 'm3'),
  RealMetroStation(id: 'm3-osm-n7302135248', name: 'Heliopolis', lineId: 'm3'),
  RealMetroStation(id: 'm3-osm-n7308408910', name: 'Haroun', lineId: 'm3'),
  RealMetroStation(id: 'm3-osm-n4979511781', name: 'Al Ahram', lineId: 'm3'),
  RealMetroStation(
    id: 'm3-osm-n4979511774',
    name: 'Koleyet El-Banat',
    lineId: 'm3',
  ),
  RealMetroStation(id: 'm3-osm-n4979511765', name: 'Stadium', lineId: 'm3'),
  RealMetroStation(id: 'm3-osm-n4979483255', name: 'Fair Zone', lineId: 'm3'),
  RealMetroStation(id: 'm3-osm-n4979483242', name: 'Abbassia', lineId: 'm3'),
  RealMetroStation(id: 'm3-osm-n4979483239', name: 'Abdou Pasha', lineId: 'm3'),
  RealMetroStation(id: 'm3-osm-n4979483237', name: 'El Geish', lineId: 'm3'),
  RealMetroStation(
    id: 'm3-eg-metro-bab-el-shaaria',
    name: 'Bab El-Shaaria',
    lineId: 'm3',
  ),
  RealMetroStation(id: 'm3-osm-n5194348150', name: 'Attaba', lineId: 'm3'),
  RealMetroStation(id: 'm3-eg-metro-nasser', name: 'Nasser', lineId: 'm3'),
  RealMetroStation(id: 'm3-osm-n9077161247', name: 'Masbero', lineId: 'm3'),
  RealMetroStation(
    id: 'm3-osm-n9077189601',
    name: 'Safaa Hegazy',
    lineId: 'm3',
  ),
  RealMetroStation(id: 'm3-osm-n9077189602', name: 'Kit Kat', lineId: 'm3'),
  RealMetroStation(id: 'm3-osm-n9077161277', name: 'Sudan', lineId: 'm3'),
  RealMetroStation(id: 'm3-osm-n9077189581', name: 'Imbaba', lineId: 'm3'),
  RealMetroStation(id: 'm3-osm-n9077189570', name: 'Al-Bohy', lineId: 'm3'),
  RealMetroStation(id: 'm3-osm-n9077391794', name: 'Al-Kawmeia', lineId: 'm3'),
  RealMetroStation(id: 'm3-osm-n9077274203', name: 'Ring Road', lineId: 'm3'),
  RealMetroStation(
    id: 'm3-osm-n11495591794',
    name: 'Rod El-Farag Axis',
    lineId: 'm3',
  ),
];
