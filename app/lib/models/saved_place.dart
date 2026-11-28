enum PlaceType { home, work, custom }

class SavedPlaceSearchSelection {
  const SavedPlaceSearchSelection({
    required this.place,
    required this.isFrom,
  });

  final SavedPlace place;
  final bool isFrom;
}

class SavedPlace {
  SavedPlace({
    required this.id,
    required this.name,
    required this.address,
    required this.lat,
    required this.lng,
    required this.type,
    required this.createdAt,
  });

  String id;
  String name;
  String address;
  double lat;
  double lng;
  PlaceType type;
  DateTime createdAt;

  bool get hasLocation => lat != 0 || lng != 0;

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'address': address,
    'lat': lat,
    'lng': lng,
    'type': type.name,
    'createdAt': createdAt.toIso8601String(),
  };

  factory SavedPlace.fromJson(Map<String, dynamic> json) => SavedPlace(
    id: json['id'] as String,
    name: json['name'] as String,
    address: json['address'] as String? ?? '',
    lat: (json['lat'] as num).toDouble(),
    lng: (json['lng'] as num).toDouble(),
    type: PlaceType.values.firstWhere(
      (value) => value.name == json['type'],
      orElse: () => PlaceType.custom,
    ),
    createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
        DateTime.now(),
  );

  SavedPlace copyWith({
    String? id,
    String? name,
    String? address,
    double? lat,
    double? lng,
    PlaceType? type,
    DateTime? createdAt,
  }) => SavedPlace(
    id: id ?? this.id,
    name: name ?? this.name,
    address: address ?? this.address,
    lat: lat ?? this.lat,
    lng: lng ?? this.lng,
    type: type ?? this.type,
    createdAt: createdAt ?? this.createdAt,
  );
}
