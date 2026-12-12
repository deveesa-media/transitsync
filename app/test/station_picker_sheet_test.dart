import 'dart:convert';
import 'dart:io';

import 'package:app/core/data/json_transit_repository.dart';
import 'package:app/core/models/enums.dart';
import 'package:app/core/models/localized_text.dart';
import 'package:app/core/models/network.dart';
import 'package:app/core/models/transit_data.dart';
import 'package:app/core/providers/transit_providers.dart';
import 'package:app/core/theme/app_theme.dart';
import 'package:app/l10n/generated/app_localizations.dart';
import 'package:app/passenger/widgets/station_picker_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('station picker shows verified Minya and Menoufia stations', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(900, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final dataset = TransitDataset.fromJson(
      jsonDecode(File('assets/data/stations.json').readAsStringSync())
          as Map<String, dynamic>,
    );
    final stations = await JsonTransitRepository(dataset: dataset)
        .getStations();
    for (final (governorateId, stationNames) in [
      ('minya', ['مغاغة', 'بني مزار', 'مطاي', 'سمالوط']),
      ('monufia', ['منوف', 'أشمون', 'شبين الكوم', 'قويسنا', 'تلا', 'الباجور']),
    ]) {
      final governorateStations = stations
          .where((station) => station.governorateId == governorateId)
          .toList();
      expect(governorateStations, isNotEmpty);

      await tester.pumpWidget(
        ProviderScope(
          key: ValueKey(governorateId),
          overrides: [
            passengerFinalStationsProvider.overrideWith(
              (ref) => Stream.value(governorateStations),
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.light,
            locale: const Locale('ar'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const Scaffold(body: StationPickerSheet()),
          ),
        ),
      );
      await tester.pumpAndSettle();

      for (final stationName in stationNames) {
        expect(find.text(stationName), findsOneWidget);
      }
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('station picker searches English and Arabic names', (
    tester,
  ) async {
    const stations = [
      Station(
        id: 'cairo-metro',
        name: LocalizedText({'en': 'Cairo Metro', 'ar': 'مترو القاهرة'}),
        governorateId: 'cairo',
      ),
      Station(
        id: 'alex-tram',
        name: LocalizedText({'en': 'Alexandria Tram', 'ar': 'ترام الإسكندرية'}),
        governorateId: 'alexandria',
        modes: [TransitMode.tram],
      ),
    ];

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          passengerFinalStationsProvider.overrideWith(
            (ref) => Stream.value(stations),
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          locale: const Locale('ar'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(viewInsets: const EdgeInsets.only(bottom: 300)),
            child: child ?? const SizedBox.shrink(),
          ),
          home: const Scaffold(
            resizeToAvoidBottomInset: false,
            body: StationPickerSheet(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpAndSettle();
    expect(find.text('القاهرة'), findsNWidgets(2));

    tester.widget<TextField>(find.byType(TextField)).onChanged!('Cairo Metro');
    await tester.pump();
    expect(find.text('القاهرة'), findsNWidgets(2));
    expect(find.text('ترام الإسكندرية'), findsNothing);

    tester.widget<TextField>(find.byType(TextField)).onChanged!('الإسكندرية');
    await tester.pump();
    expect(find.text('ترام الإسكندرية'), findsNothing);
    expect(find.text('القاهرة'), findsNothing);
  });
}
