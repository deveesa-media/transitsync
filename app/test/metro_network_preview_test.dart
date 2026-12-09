import 'package:app/admin/screens/metro_preview_screen.dart';
import 'package:app/core/data/urban_transit_network_service.dart';
import 'package:app/core/models/metro_network_preview.dart';
import 'package:app/core/models/transit_data.dart';
import 'package:app/core/models/urban_transit_network.dart';
import 'package:app/core/services/api_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late UrbanTransitNetworkData network;
  late MetroNetworkPreview preview;
  late TransitDataset dataset;

  setUpAll(() async {
    network = await loadLocalUrbanTransitNetwork();
    dataset = await BundledTransitDataSource().load();
    preview = MetroNetworkPreview.fromNetworkData(network, dataset);
  });

  test('builds all station entries as unverified admin preview data', () {
    expect(preview.stations, hasLength(89));
    expect(preview.uniqueStationCount, 84);
    expect(preview.stationsForLine(1), hasLength(35));
    expect(preview.stationsForLine(2), hasLength(20));
    expect(preview.stationsForLine(3), hasLength(34));
    expect(preview.stations.every((station) => !station.verified), isTrue);
    expect(
      preview.stations.every((station) => station.governorate != null),
      isTrue,
      reason: preview.stations
          .where((station) => station.governorate == null)
          .map(
            (station) =>
                'line ${station.line} order ${station.order}: ${station.name}',
          )
          .join(', '),
    );

    final firstStation = preview.stationAt(1, 1);
    expect(firstStation.name, 'حلوان');
    expect(firstStation.toJson(), containsPair('transportType', 'metro'));
    expect(firstStation.toJson(), containsPair('line', 1));
    expect(firstStation.toJson(), containsPair('order', 1));
    expect(firstStation.toJson(), containsPair('verified', false));
    expect(preview.stationAt(1, 19).transfer, isTrue);
    expect(preview.stationAt(2, 9).transfer, isTrue);
    expect(preview.stationAt(3, 1).transfer, isTrue);
    expect(preview.stationAt(3, 23).transfer, isTrue);
    expect(preview.stationAt(3, 23).branches, [
      'trunk',
      'rod-el-farag',
      'cairo-university',
    ]);
  });

  test('calculates the requested direct and cross-line fares', () {
    final helwanToShohadaa = preview.calculateMetroPrice(
      preview.stationAt(1, 1),
      preview.stationAt(1, 22),
    );
    expect(helwanToShohadaa.stationCount, 21);
    expect(helwanToShohadaa.priceEgp, 15);
    expect(helwanToShohadaa.transferStations, isEmpty);

    final adlyToCairoUniversity = preview.calculateMetroPrice(
      preview.stationAt(3, 1),
      preview.stationAt(2, 15),
    );
    expect(adlyToCairoUniversity.stationCount, 24);
    expect(adlyToCairoUniversity.priceEgp, 20);
    expect(adlyToCairoUniversity.transferStations, ['العتبة']);
  });

  test('keeps the third-line branches connected only through Kit Kat', () {
    final rodElFaragToTawfiqeya = preview.calculateMetroPrice(
      preview.stationAt(3, 29),
      preview.stationAt(3, 30),
    );
    expect(rodElFaragToTawfiqeya.stationCount, 7);
    expect(rodElFaragToTawfiqeya.priceEgp, 10);
  });

  test('supports reduced fares and monthly pass values', () {
    final from = preview.stationAt(1, 1);
    final to = preview.stationAt(1, 22);
    expect(
      preview
          .calculateMetroPrice(
            from,
            to,
            category: MetroFareCategory.seniorMilitaryPolice,
          )
          .priceEgp,
      8,
    );
    expect(
      preview
          .calculateMetroPrice(
            from,
            to,
            category: MetroFareCategory.accessibility,
          )
          .priceEgp,
      5,
    );
    expect(MetroNetworkPreview.monthlyPasses.map((pass) => pass.priceEgp), [
      390,
      440,
      510,
      600,
    ]);
  });

  testWidgets('shows the requested route examples in the admin preview', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(900, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        home: MetroPreviewScreen(network: network, sourceDataset: dataset),
      ),
    );
    await tester.pump();

    expect(find.byKey(const ValueKey('metro-preview-result')), findsOneWidget);
    expect(
      find.text('من حلوان إلى الشهداء = 21 محطة = 15 جنيه (تقديري)'),
      findsNWidgets(2),
    );
    expect(
      find.text(
        'من عدلي منصور إلى جامعة القاهرة = 24 محطة = 20 جنيه (تقديري)',
      ),
      findsOneWidget,
    );
    expect(find.text('هتبدل في محطة العتبة'), findsOneWidget);
    expect(find.text('إجمالي مواضع المحطات: 89'), findsOneWidget);
    expect(
      find.textContaining('المواعيد والأسعار تقديرية'),
      findsOneWidget,
    );
  });
}
