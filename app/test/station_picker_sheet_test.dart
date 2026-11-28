import 'package:app/core/models/localized_text.dart';
import 'package:app/core/models/network.dart';
import 'package:app/core/providers/transit_providers.dart';
import 'package:app/core/theme/app_theme.dart';
import 'package:app/l10n/generated/app_localizations.dart';
import 'package:app/passenger/widgets/station_picker_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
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
      ),
    ];

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          localNearbyStationsProvider.overrideWith((ref) async => stations),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          locale: const Locale('ar'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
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
    expect(find.text('مترو القاهرة'), findsOneWidget);

    tester.widget<TextField>(find.byType(TextField)).onChanged!('Cairo Metro');
    await tester.pump();
    expect(find.text('مترو القاهرة'), findsOneWidget);
    expect(find.text('ترام الإسكندرية'), findsNothing);

    tester.widget<TextField>(find.byType(TextField)).onChanged!('الإسكندرية');
    await tester.pump();
    expect(find.text('ترام الإسكندرية'), findsOneWidget);
    expect(find.text('مترو القاهرة'), findsNothing);
  });
}
