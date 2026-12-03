import 'package:app/core/utils/metro_station_utils.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('platform direction is removed from metro station names', () {
    expect(
      cleanMetroStationName(
        'رصيف اتجاه المرج / حلوان محطة مترو عين حلوان',
      ),
      'عين حلوان',
    );
    expect(
      cleanMetroStationName('رصيف اتجاه المرج / حلوان محطة مترو الشهداء'),
      'الشهداء',
    );
  });
}
