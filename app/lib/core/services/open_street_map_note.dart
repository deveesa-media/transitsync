import 'package:latlong2/latlong.dart';

Uri openStreetMapNoteUri(LatLng position) => Uri.parse(
  'https://www.openstreetmap.org/note/new'
  '#map=18/${position.latitude.toStringAsFixed(5)}'
  '/${position.longitude.toStringAsFixed(5)}',
);
