import 'dart:convert';
import 'dart:io';

import 'package:app/core/models/enums.dart';
import 'package:app/core/models/local_transit_data.dart';
import 'package:app/core/models/localized_text.dart';
import 'package:app/core/models/network.dart';
import 'package:app/core/models/transit_data.dart';
import 'package:app/core/models/trip.dart';
import 'package:app/core/providers/settings_provider.dart';
import 'package:app/core/providers/transit_data_provider.dart';
import 'package:app/core/providers/transit_providers.dart';
import 'package:app/core/services/local_transit_services.dart';
import 'package:app/core/services/saved_route_codec.dart';
import 'package:app/core/theme/app_theme.dart';
import 'package:app/l10n/generated/app_localizations.dart';
import 'package:app/passenger/screens/saved_items_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

late TransitDataset dataset;

SavedRoute _route() => SavedRoute(
  id: 'start|end|trip',
  fromId: 'start',
  toId: 'end',
  fromName: 'Start',
  toName: 'End',
  trip: const Trip(
    id: 'trip',
    departureMinuteOfDay: 480,
    totalMinutes: 25,
    waitMinutes: 5,
    transfers: 1,
    crowd: CrowdLevel.medium,
    crowdSource: CrowdSource.predicted,
    isLive: false,
    legs: [
      TripLeg(
        mode: TransitMode.metro,
        lineCode: 'M1',
        from: LocalizedText({'en': 'Start'}),
        to: LocalizedText({'en': 'End'}),
        minutes: 25,
      ),
    ],
  ),
  source: 'simulation',
  savedAt: DateTime.utc(2025, 1, 1),
);

String _malformedNestedCode() {
  final payload = jsonEncode({
    'id': 'start|end|trip',
    'from_id': 'start',
    'to_id': 'end',
    'from_name': 'Start',
    'to_name': 'End',
    'trip': <String, Object?>{},
    'source': 'simulation',
    'saved_at': '2025-01-01T00:00:00.000Z',
  });
  return '${SavedRouteCodec.prefix}${base64Url.encode(utf8.encode(payload))}';
}

Future<SharedPreferences> _pumpSavedItems(
  WidgetTester tester, {
  Map<String, Object> initialValues = const {},
}) async {
  SharedPreferences.setMockInitialValues(initialValues);
  final preferences = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(preferences),
        transitDatasetProvider.overrideWith((ref) async => dataset),
        stationsProvider.overrideWith((ref) async => const <Station>[]),
        lineStatusProvider.overrideWith((ref) async => const <LineStatus>[]),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: const SavedItemsScreen(),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return preferences;
}

Future<void> _openImportDialog(WidgetTester tester) async {
  await tester.tap(find.text('Import route code').first);
  await tester.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    final json = jsonDecode(
      File('assets/data/transit_data.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    dataset = TransitDataset.fromJson(json);
  });

  test('route codec handles empty, corrupt, and malformed nested payloads', () {
    final codec = SavedRouteCodec();

    expect(codec.decode(codec.encode(_route())).id, _route().id);
    expect(() => codec.decode(''), throwsFormatException);
    expect(
      () => codec.decode('${SavedRouteCodec.prefix}%%%'),
      throwsFormatException,
    );
    expect(() => codec.decode(_malformedNestedCode()), throwsFormatException);
  });

  testWidgets(
    'closing the route import dialog does not leave a disposed field',
    (tester) async {
      await _pumpSavedItems(tester);
      await _openImportDialog(tester);

      await tester.tap(find.text('Cancel'));
      await tester.pump();
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('stale favorite references are shown as unavailable', (
    tester,
  ) async {
    await _pumpSavedItems(
      tester,
      initialValues: {
        'transitsync.favorites.v1.stations': '["removed-station-id"]',
      },
    );

    expect(find.text('Unavailable in the current dataset'), findsOneWidget);
    expect(find.text('removed-station-id'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('empty and malformed route codes show an inline error', (
    tester,
  ) async {
    await _pumpSavedItems(tester);
    await _openImportDialog(tester);

    await tester.tap(find.text('Import route code').last);
    await tester.pump();
    expect(
      find.text('This route code is invalid or unsupported.'),
      findsOneWidget,
    );
    expect(find.byType(AlertDialog), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey('saved-route-code-field')),
      _malformedNestedCode(),
    );
    await tester.tap(find.text('Import route code').last);
    await tester.pump();
    expect(
      find.text('This route code is invalid or unsupported.'),
      findsOneWidget,
    );
    expect(find.byType(AlertDialog), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('clipboard import saves the route and reports duplicates', (
    tester,
  ) async {
    final preferences = await _pumpSavedItems(tester);
    final code = SavedRouteCodec().encode(_route());
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async =>
          call.method == 'Clipboard.getData' ? {'text': code} : null,
    );
    await _openImportDialog(tester);

    await tester.tap(find.text('Paste from clipboard'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Import route code').last);
    await tester.pumpAndSettle();

    expect(find.text('Start → End'), findsOneWidget);
    expect(SavedRoutesService(preferences).load().single.id, _route().id);

    await _openImportDialog(tester);
    await tester.enterText(
      find.byKey(const ValueKey('saved-route-code-field')),
      code,
    );
    await tester.tap(find.text('Import route code').last);
    await tester.pump();

    expect(find.text('This route is already saved.'), findsOneWidget);
    expect(find.byType(AlertDialog), findsOneWidget);
    expect(SavedRoutesService(preferences).load(), hasLength(1));
    expect(tester.takeException(), isNull);
  });
}
