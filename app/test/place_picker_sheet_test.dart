import 'dart:io';

import 'package:app/core/data/egypt_governorates.dart';
import 'package:app/core/data/json_transit_repository.dart';
import 'package:app/core/models/enums.dart';
import 'package:app/core/models/localized_text.dart';
import 'package:app/core/models/network.dart';
import 'package:app/core/models/transit_data.dart';
import 'package:app/core/providers/transit_providers.dart';
import 'package:app/core/services/api_service.dart';
import 'package:app/core/theme/app_theme.dart';
import 'package:app/core/theme/app_spacing.dart';
import 'package:app/core/widgets/app_list_row.dart';
import 'package:app/l10n/generated/app_localizations.dart';
import 'package:app/passenger/widgets/place_picker_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('retrying station load starts a fresh backend request', (
    tester,
  ) async {
    var requests = 0;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          planTripStationsProvider.overrideWith((ref) async {
            requests++;
            if (requests == 1) throw const FormatException('offline');
            return <Station>[];
          }),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          locale: const Locale('ar'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(
            body: PlacePickerSheet(planTripRegionsOnly: true),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(requests, 1);

    await tester.tap(find.text('حاول تاني'));
    await tester.pumpAndSettle();

    expect(requests, 2);
  });

  testWidgets('station load failure shows an error and retry action', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          planTripStationsProvider.overrideWith(
            (ref) async => throw const FormatException('offline'),
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          locale: const Locale('ar'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(
            body: PlacePickerSheet(planTripRegionsOnly: true),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(
      tester.element(find.byType(PlacePickerSheet)),
    );
    expect(find.text(l10n.errorBody), findsOneWidget);
    expect(find.text(l10n.retryStations), findsOneWidget);
  });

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

  testWidgets('Minya places use theme text without an OSM marker', (
    tester,
  ) async {
    final minya = egyptGovernorates.singleWhere(
      (governorate) => governorate.id == 'minya',
    );
    const station = Station(
      id: 'minya-final',
      name: LocalizedText({'ar': 'مغاغة', 'en': 'Maghagha'}),
      governorateId: 'minya',
      modes: [TransitMode.train],
      source: DataSource.official,
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          governoratesProvider.overrideWith((ref) async => [minya]),
          stationsProvider.overrideWith((ref) async => [station]),
          planTripStationsProvider.overrideWith((ref) async => [station]),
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

    final stationName = tester.widget<Text>(
      find.descendant(
        of: find.byType(AppListRow),
        matching: find.text('مغاغة'),
      ),
    );
    final search = tester.widget<TextField>(find.byType(TextField));
    final list = tester.widget<ListView>(find.byType(ListView));
    final theme = Theme.of(tester.element(find.byType(AppListRow)));
    expect(stationName.style?.color, theme.colorScheme.onSurface);
    expect(search.style?.color, AppColors.textOnCard);
    expect(search.decoration?.hintStyle?.color, AppColors.hintLight);
    expect(
      list.padding,
      const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.xs,
        AppSpacing.md,
        90,
      ),
    );
    expect(find.byIcon(Icons.map_outlined), findsNothing);
    expect(find.textContaining('OpenStreet'), findsNothing);
  });

  testWidgets('trip picker displays FINAL stations directly', (tester) async {
    final dataset = parseTransitDataset(
      File('assets/data/egypt_transit_FINAL.json').readAsStringSync(),
    );
    final repository = JsonTransitRepository(dataset: dataset);
    final loadedStations = await repository.getStations();
    expect(loadedStations, hasLength(415));
    final finalStation = loadedStations.first;
    final station = Station(
      id: finalStation.id,
      name: finalStation.name,
      governorateId: 'minya',
      modes: finalStation.modes,
      source: DataSource.official,
    );
    final stationName = station.name.values['ar']!;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          stationsProvider.overrideWith((ref) async => [station]),
          planTripStationsProvider.overrideWith((ref) async => [station]),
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

    expect(
      find.descendant(
        of: find.byType(AppListRow),
        matching: find.text(stationName),
      ),
      findsOneWidget,
    );
    expect(find.text('قريباً'), findsNothing);
  });

  testWidgets('trip picker skips stations without a governorate mapping', (
    tester,
  ) async {
    const validStation = Station(
      id: 'minya-valid',
      name: LocalizedText({'ar': 'محطة المنيا', 'en': 'Minya Station'}),
      governorateId: 'minya',
      modes: [TransitMode.train],
      source: DataSource.official,
    );
    const unmappedStation = Station(
      id: 'unmapped-station',
      name: LocalizedText({'ar': 'محطة بلا محافظة', 'en': 'Unmapped Station'}),
      governorateId: 'unknown-governorate',
      modes: [TransitMode.train],
      source: DataSource.official,
    );
    const duplicateStation = Station(
      id: 'minya-valid-duplicate',
      name: LocalizedText({'ar': 'محطة المنيا', 'en': 'Minya Station'}),
      governorateId: 'minya',
      modes: [TransitMode.train],
      source: DataSource.official,
    );
    const unnamedStation = Station(
      id: 'unnamed-station',
      name: LocalizedText({'ar': 'عنصر بدون اسم'}),
      governorateId: 'minya',
      modes: [TransitMode.train],
      source: DataSource.official,
    );
    const csvNamedStation = Station(
      id: 'csv-named-station',
      name: LocalizedText({'ar': 'csv_station_missing_name'}),
      governorateId: 'minya',
      modes: [TransitMode.train],
      source: DataSource.official,
    );
    const emptyNamedStation = Station(
      id: 'empty-named-station',
      name: LocalizedText({'ar': ''}),
      governorateId: 'minya',
      modes: [TransitMode.train],
      source: DataSource.official,
    );
    const cleanMayStation = Station(
      id: 'clean-may-station',
      name: LocalizedText({'ar': '15 ث وف ماي', 'en': '15th of May'}),
      governorateId: 'cairo',
      modes: [TransitMode.train],
      source: DataSource.official,
    );
    const cleanDistrictStation = Station(
      id: 'clean-district-station',
      name: LocalizedText({'ar': '6ث ديستريكت', 'en': '6th District'}),
      governorateId: 'cairo',
      modes: [TransitMode.train],
      source: DataSource.official,
    );
    const badTranslationStation = Station(
      id: 'bad-translation-station',
      name: LocalizedText({
        'ar': '400 يجيبتيان بووندس تو داهاب',
        'en': '400 Egyptian Pounds to Dahab',
      }),
      governorateId: 'cairo',
      modes: [TransitMode.train],
      source: DataSource.official,
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          planTripStationsProvider.overrideWith(
            (ref) async => [
              validStation,
              unmappedStation,
              duplicateStation,
              unnamedStation,
              csvNamedStation,
              emptyNamedStation,
              cleanMayStation,
              cleanDistrictStation,
              badTranslationStation,
            ],
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          locale: const Locale('ar'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(
            body: PlacePickerSheet(planTripRegionsOnly: true),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('محطة المنيا'), findsOneWidget);
    expect(find.text('15th of May'), findsNothing);
    expect(find.text('6th District'), findsNothing);
    expect(find.text('محطة بلا محافظة'), findsNothing);
    expect(find.text('عنصر بدون اسم'), findsNothing);
    expect(find.text('csv_station_missing_name'), findsNothing);
    expect(find.text('400 Egyptian Pounds to Dahab'), findsNothing);
    expect(find.text('Unknown'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'station search matches Arabic and English names in either UI language',
    (tester) async {
      const station = Station(
        id: 'cairo-central',
        name: LocalizedText({'ar': 'محطة القاهرة', 'en': 'Cairo Central'}),
        governorateId: 'cairo',
        modes: [TransitMode.train],
        source: DataSource.official,
      );

      for (final locale in [const Locale('en'), const Locale('ar')]) {
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              planTripStationsProvider.overrideWith((ref) async => [station]),
            ],
            child: MaterialApp(
              theme: AppTheme.darkTheme,
              locale: locale,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: const Scaffold(
                body: PlacePickerSheet(planTripRegionsOnly: true),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final countryLabel = find.text(
          locale.languageCode == 'en' ? 'Egypt' : 'مصر',
        );
        expect(countryLabel, findsOneWidget);
        final countryText = tester.widget<Text>(countryLabel);
        expect(countryText.style?.color, AppColors.textOnScaffoldDark);

        final searchField = find.byType(TextField);
        final expectedStationName = locale.languageCode == 'en'
            ? 'Cairo Central'
            : 'محطة القاهرة';
        for (final query in ['cairo', 'القاهره']) {
          await tester.enterText(searchField, query);
          await tester.pumpAndSettle();
          expect(find.text(expectedStationName), findsOneWidget);
        }
      }
      expect(tester.takeException(), isNull);
    },
  );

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
