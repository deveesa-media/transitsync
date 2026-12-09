import 'package:app/core/data/urban_transit_network_service.dart';
import 'package:app/core/models/urban_transit_network.dart';
import 'package:app/core/providers/urban_transit_network_provider.dart';
import 'package:app/core/theme/app_theme.dart';
import 'package:app/core/widgets/app_map.dart';
import 'package:app/l10n/generated/app_localizations.dart';
import 'package:app/admin/screens/urban_networks_admin_screen.dart';
import 'package:app/passenger/screens/urban_transit_screen.dart';
import 'package:app/passenger/widgets/passenger_navigation_shell.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late UrbanTransitNetworkData network;

  setUpAll(() async {
    network = await loadLocalUrbanTransitNetwork();
  });

  test('loads the provided metro, LRT, monorail and BRT station order', () {
    expect(network.linesFor(UrbanTransportMode.metro), hasLength(3));
    expect(
      network.linesFor(UrbanTransportMode.metro)[0].stations,
      hasLength(35),
    );
    expect(
      network.linesFor(UrbanTransportMode.metro)[1].stations,
      hasLength(20),
    );
    expect(
      network.linesFor(UrbanTransportMode.metro)[2].stations,
      hasLength(34),
    );
    expect(
      network.lines.singleWhere((line) => line.id == 'lrt-capital').stations,
      hasLength(12),
    );
    expect(
      network
          .linesFor(UrbanTransportMode.monorail)
          .map((line) => line.stations.length),
      [22],
    );
    expect(
      network.linesFor(UrbanTransportMode.brt).single.stations,
      hasLength(30),
    );
    expect(
      network.linesFor(UrbanTransportMode.metro)[0].stations.first.name,
      'حلوان',
    );
    expect(
      network.linesFor(UrbanTransportMode.metro)[0].stations.last.name,
      'المرج الجديدة',
    );
    final firstLineStations = network
        .linesFor(UrbanTransportMode.metro)
        .first
        .stations;
    expect(
      firstLineStations
          .where(
            (station) => [
              'أنور السادات',
              'جمال عبد الناصر',
              'أحمد عرابي',
            ].contains(station.name),
          )
          .every((station) => station.lat != null && station.lng != null),
      isTrue,
    );
    expect(firstLineStations.map((station) => station.name).toList(), [
      'حلوان',
      'عين حلوان',
      'جامعة حلوان',
      'وادي حوف',
      'حدائق حلوان',
      'المعصرة',
      'طرة الأسمنت',
      'كوتسيكا',
      'طرة البلد',
      'ثكنات المعادي',
      'المعادي',
      'حدائق المعادي',
      'دار السلام',
      'الزهراء',
      'مار جرجس',
      'الملك الصالح',
      'السيدة زينب',
      'سعد زغلول',
      'أنور السادات',
      'جمال عبد الناصر',
      'أحمد عرابي',
      'الشهداء',
      'غمرة',
      'الدمرداش',
      'منشية الصدر',
      'كوبري القبة',
      'حمامات القبة',
      'سراي القبة',
      'حدائق الزيتون',
      'حلمية الزيتون',
      'المطرية',
      'عين شمس',
      'عزبة النخل',
      'المرج',
      'المرج الجديدة',
    ]);
    for (final line in network.linesFor(UrbanTransportMode.metro)) {
      final missingCoordinates = line.stations
          .where((station) => station.lat == null || station.lng == null)
          .map((station) => station.name)
          .toList();
      expect(
        missingCoordinates,
        isEmpty,
        reason:
            '${line.id} has no line-matched coordinates for: '
            '${missingCoordinates.join(', ')}',
      );
    }
    expect(
      network.lines
          .singleWhere((line) => line.id == 'lrt-capital')
          .stations
          .where((station) => station.lat != null && station.lng != null),
      isNotEmpty,
    );
    expect(
      network.lines
          .singleWhere((line) => line.id == 'monorail-east')
          .stations
          .where((station) => station.isVerified),
      hasLength(22),
    );
    expect(
      network.lines
          .singleWhere((line) => line.id == 'brt-ring-road')
          .stations
          .where((station) => station.isVerified),
      hasLength(21),
    );
    expect(
      network.lines
          .singleWhere((line) => line.id == 'lrt-capital')
          .stations
          .where((station) => station.isVerified),
      hasLength(7),
    );
    expect(
      network.lines
          .singleWhere((line) => line.id == 'brt-ring-road')
          .stations
          .where((station) => !station.hasCoordinates),
      hasLength(9),
    );
  });

  test('loads local urban lines and fare bands for the passenger provider', () {
    expect(network.linesFor(UrbanTransportMode.metro), hasLength(3));
    expect(network.linesFor(UrbanTransportMode.lrt), hasLength(2));
    expect(network.linesFor(UrbanTransportMode.monorail), hasLength(2));
    expect(network.linesFor(UrbanTransportMode.brt), hasLength(1));
    expect(network.faresFor(UrbanTransportMode.metro), isNotEmpty);
    expect(network.faresFor(UrbanTransportMode.lrt), isNotEmpty);
    expect(network.faresFor(UrbanTransportMode.monorail), isNotEmpty);
    expect(network.faresFor(UrbanTransportMode.brt), isNotEmpty);
  });

  test('loads the supplied fare bands from the master data', () {
    expect(
      network.faresFor(UrbanTransportMode.metro).map((band) => band.priceEgp),
      [10, 12, 15, 20],
    );
    expect(
      network.faresFor(UrbanTransportMode.lrt).map((band) => band.priceEgp),
      [10, 15, 20],
    );
    expect(
      network
          .faresFor(UrbanTransportMode.monorail)
          .map((band) => band.priceEgp),
      [20, 40, 55, 80],
    );
    expect(
      network.faresFor(UrbanTransportMode.brt).map((band) => band.priceEgp),
      [5, 10, 15, 20, 25, 30, 35],
    );
  });

  test('normalizes Arabic names before matching existing station data', () {
    expect(
      normalizeNetworkStationName('مَحَطَّةُ أَبُو قُرْقَاص'),
      normalizeNetworkStationName('ابو قرقاص'),
    );
  });

  test('corrects reversed stored Cairo coordinates when reading stations', () {
    final station = NetworkStation.fromFirestore(UrbanTransportMode.metro, {
      'id': 'helwan',
      'lineId': 'm1',
      'name': 'حلوان',
      'order': 0,
      'lat': 31.33423,
      'lng': 29.84989,
    });

    expect(station.lat, closeTo(29.84989, 0.000001));
    expect(station.lng, closeTo(31.33423, 0.000001));
  });

  test(
    'preserves correctly ordered Cairo coordinates when reading stations',
    () {
      final station = NetworkStation.fromFirestore(UrbanTransportMode.metro, {
        'id': 'helwan',
        'lineId': 'm1',
        'name': 'حلوان',
        'order': 0,
        'lat': 29.84989,
        'lng': 31.33423,
      });

      expect(station.lat, closeTo(29.84989, 0.000001));
      expect(station.lng, closeTo(31.33423, 0.000001));
    },
  );

  test('local urban Helwan station has latitude before longitude', () {
    final helwan = network.lines
        .singleWhere((line) => line.id == 'm1')
        .stations
        .first;

    expect(helwan.name, 'حلوان');
    expect(helwan.lat, closeTo(29.84989, 0.001));
    expect(helwan.lng, closeTo(31.33423, 0.001));
  });

  test('loads the verified Arts and Culture City LRT coordinates', () {
    final newCapital = network.lines
        .singleWhere((line) => line.id == 'lrt-capital')
        .stations
        .last;
    expect(newCapital.name, 'مدينة الفنون والثقافة');
    expect(newCapital.lat, closeTo(30.013647, 0.000001));
    expect(newCapital.lng, closeTo(31.725048, 0.000001));
    expect(newCapital.isVerified, isTrue);
  });

  test('loads only the operational 22-stop East Nile Monorail', () {
    final stations = network.lines
        .singleWhere((line) => line.id == 'monorail-east')
        .stations;
    expect(stations, hasLength(22));
    expect(stations.first.name, 'استاد القاهرة');
    expect(stations.last.name, 'مدينة العدالة');
    expect(network.lines.where((line) => line.id == 'monorail-west'), isEmpty);
  });

  testWidgets('calculates the fare after selecting two metro stations', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(900, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          urbanTransitNetworkProvider.overrideWith((ref) async => network),
        ],
        child: const MaterialApp(
          locale: Locale('ar'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: UrbanTransitScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final fromStationPicker = find.byKey(const ValueKey('urban-from-m1'));
    await tester.ensureVisible(fromStationPicker);
    await tester.tap(fromStationPicker);
    await tester.pumpAndSettle();
    await tester.tap(find.text('حلوان').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('urban-to-m1')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('عين حلوان').last);
    await tester.pumpAndSettle();

    expect(find.text('1 محطة'), findsOneWidget);
    expect(find.text('6 جنيه'), findsOneWidget);

    final m1 = network.lines.singleWhere((line) => line.id == 'm1');
    final m1LastStation = m1.stations.last;
    await tester.tap(find.byKey(const ValueKey('urban-to-m1')));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text(m1LastStation.name),
      240,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text(m1LastStation.name).last);
    await tester.pumpAndSettle();
    expect(find.text('15 جنيه'), findsOneWidget);

    final m2 = network.lines.singleWhere((line) => line.id == 'm2');
    await tester.tap(find.byKey(const ValueKey('urban-line-metro')));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining(m2.stations.first.name).last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('urban-from-m2')));
    await tester.pumpAndSettle();
    await tester.tap(find.text(m2.stations.first.name).last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('urban-to-m2')));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text(m2.stations.last.name),
      240,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text(m2.stations.last.name).last);
    await tester.pumpAndSettle();
    expect(find.text('12 جنيه'), findsOneWidget);
  });

  testWidgets(
    'urban transit line and station names use the selected language',
    (tester) async {
      tester.view.physicalSize = const Size(900, 1200);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      for (final locale in [
        const Locale('en'),
        const Locale('de'),
        const Locale('fr'),
      ]) {
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              urbanTransitNetworkProvider.overrideWith((ref) async => network),
            ],
            child: MaterialApp(
              theme: AppTheme.darkTheme,
              locale: locale,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: const UrbanTransitScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          tester.widget<Scaffold>(find.byType(Scaffold).first).backgroundColor,
          AppColors.scaffoldDark,
        );
        expect(find.textContaining('Helwan'), findsWidgets);
        expect(find.textContaining('El Marg El Gedida'), findsWidgets);
        expect(find.text('حلوان'), findsNothing);
        expect(find.text('الخط الأول - حلوان - المرج الجديدة'), findsNothing);
      }
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Home tab returns home; urban transit opens only on tap', (
    tester,
  ) async {
    final router = GoRouter(
      initialLocation: '/',
      routes: [
        StatefulShellRoute.indexedStack(
          builder: (context, state, navigationShell) =>
              PassengerNavigationShell(navigationShell: navigationShell),
          branches: [
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/',
                  builder: (context, state) => Scaffold(
                    body: Center(
                      child: TextButton(
                        onPressed: () => context.push('/urban-transit'),
                        child: const Text('Open lines'),
                      ),
                    ),
                  ),
                ),
                GoRoute(
                  path: '/urban-transit',
                  builder: (context, state) =>
                      const Scaffold(body: Center(child: Text('Lines page'))),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/map',
                  builder: (context, state) =>
                      const Scaffold(body: Center(child: Text('Map page'))),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/search',
                  builder: (context, state) =>
                      const Scaffold(body: Center(child: Text('Search page'))),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/profile',
                  builder: (context, state) =>
                      const Scaffold(body: Center(child: Text('Profile page'))),
                ),
              ],
            ),
          ],
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      MaterialApp.router(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Lines page').hitTestable(), findsNothing);
    await tester.tap(find.text('Open lines'));
    await tester.pumpAndSettle();
    expect(find.text('Lines page').hitTestable(), findsOneWidget);

    final l10n = AppLocalizations.of(tester.element(find.text('Lines page')));
    await tester.tap(find.text(l10n.navigationMap));
    await tester.pumpAndSettle();
    expect(find.text('Map page').hitTestable(), findsOneWidget);

    await tester.tap(find.text(l10n.navigationHome));
    await tester.pumpAndSettle();
    expect(find.text('Open lines').hitTestable(), findsOneWidget);
    expect(find.text('Lines page').hitTestable(), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('admin can view and manage seeded network stations', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          urbanTransitAdminNetworkProvider.overrideWith((ref) async => network),
        ],
        child: const MaterialApp(
          locale: Locale('ar'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: UrbanNetworksAdminScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('الخط الأول - حلوان - المرج الجديدة'), findsNWidgets(2));
    expect(find.text('حلوان'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('urban-admin-add-station')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('urban-admin-metro-preview')),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const ValueKey('urban-admin-mode')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('الأتوبيس الترددي').last);
    await tester.pumpAndSettle();
    expect(find.text('مسودة - مخفية'), findsNothing);
    expect(find.text('الإسكندرية الزراعي'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('urban-admin-mode')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('المترو').last);
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('تعديل').first);
    await tester.pump();

    final map = tester.widget<AppMap>(find.byType(AppMap));
    map.onTap!(30.123456, 31.654321);
    await tester.pump();
    expect(
      tester
          .widget<TextFormField>(
            find.widgetWithText(TextFormField, 'خط العرض (اختياري)'),
          )
          .controller!
          .text,
      '30.123456',
    );
    expect(
      tester
          .widget<TextFormField>(
            find.widgetWithText(TextFormField, 'خط الطول (اختياري)'),
          )
          .controller!
          .text,
      '31.654321',
    );
  });
}
