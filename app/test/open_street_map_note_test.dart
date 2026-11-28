import 'package:app/core/services/open_street_map_note.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';

void main() {
  test('builds a map note link with five-decimal coordinates', () {
    final uri = openStreetMapNoteUri(const LatLng(30.123456, 31.987654));

    expect(uri.scheme, 'https');
    expect(uri.host, 'www.openstreetmap.org');
    expect(uri.path, '/note/new');
    expect(uri.fragment, 'map=18/30.12346/31.98765');
  });
}
