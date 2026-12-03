import 'dart:convert';
import 'dart:io';

import 'package:app/core/data/egypt_governorates.dart';
import 'package:app/core/data/json_transit_repository.dart';
import 'package:app/core/models/enums.dart';
import 'package:app/core/models/localized_text.dart';
import 'package:app/core/models/network.dart';
import 'package:app/core/models/transit_data.dart';
import 'package:app/core/providers/transit_providers.dart';
import 'package:app/core/theme/app_theme.dart';
import 'package:app/core/widgets/app_list_row.dart';
import 'package:app/l10n/generated/app_localizations.dart';
import 'package:app/passenger/widgets/place_picker_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('empty station results show a retry action', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          governoratesProvider.overrideWith(
            (ref) async =>
                egyptGovernorates.where((item) => item.id == 'minya').toList(),
          ),
          stationsProvider.overrideWith((ref) async => <Station>[]),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          locale: const Locale('ar'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(body: PlacePickerSheet()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('المنيا'));
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(
      tester.element(find.byType(PlacePickerSheet)),
    );
    expect(find.text(l10n.resultsNoStations), findsOneWidget);
    expect(find.text(l10n.retry), findsOneWidget);
    expect(find.byType(ListView), findsNothing);
  });

  testWidgets('train filter shows real Minya and Beni Suef stations', (
    tester,
  ) async {
    final dataset = TransitDataset.fromJson(
      jsonDecode(File('assets/data/transit_data.json').readAsStringSync())
          as Map<String, dynamic>,
    );
    final repository = JsonTransitRepository(dataset: dataset);
    final loadedStations = await repository.getStations();
    expect(
      loadedStations.where((station) => station.governorateId == 'minya'),
      isNotEmpty,
    );
    expect(
      loadedStations
          .where((station) => station.name.values['ar'] == 'مغاغة')
          .single
          .modes,
      contains(TransitMode.train),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          governoratesProvider.overrideWith(
            (ref) => repository.getGovernorates(),
          ),
          stationsProvider.overrideWith((ref) => repository.getStations()),
          planTripStationsProvider.overrideWith(
            (ref) => repository.getStations(),
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          locale: const Locale('ar'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(
            body: PlacePickerSheet(
              planTripRegionsOnly: true,
              selectedMode: TransitMode.train,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('المنيا').first);
    await tester.pumpAndSettle();
    final stationSearch = find.byType(TextField).last;
    for (final name in ['مغاغة', 'بنى مزار', 'محطة أبا الوقف', 'محطة إشنين']) {
      await tester.enterText(stationSearch, name);
      await tester.pumpAndSettle();
      expect(
        find.descendant(of: find.byType(AppListRow), matching: find.text(name)),
        findsOneWidget,
      );
      await tester.enterText(stationSearch, '');
      await tester.pumpAndSettle();
    }
    expect(find.byIcon(Icons.arrow_back), findsOneWidget);

    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'بني سويف');
    await tester.pumpAndSettle();
    await tester.tap(find.text('بني سويف').last);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'الفنت');
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byType(AppListRow),
        matching: find.text('الفنت'),
      ),
      findsOneWidget,
    );
    expect(find.text('قريباً'), findsNothing);
  });

  testWidgets('governorate list keeps a station without GPS', (tester) async {
    const station = Station(
      id: 'minya-no-gps',
      name: LocalizedText({
        'ar': 'محطة بلا إحداثيات',
        'en': 'Station without GPS',
      }),
      governorateId: 'minya',
    );
    final minya = egyptGovernorates.singleWhere(
      (governorate) => governorate.id == 'minya',
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          governoratesProvider.overrideWith((ref) async => [minya]),
          stationsProvider.overrideWith((ref) async => [station]),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          locale: const Locale('ar'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(body: PlacePickerSheet()),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('المنيا'));
    await tester.pumpAndSettle();

    expect(find.text('محطة بلا إحداثيات'), findsOneWidget);
  });
}
