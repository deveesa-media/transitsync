import 'package:app/core/models/local_transit_data.dart';
import 'package:app/core/models/network.dart';
import 'package:app/core/models/transit_data.dart';
import 'package:app/core/providers/local_transit_provider.dart';
import 'package:app/core/providers/transit_data_provider.dart';
import 'package:app/core/providers/transit_providers.dart';
import 'package:app/core/theme/app_theme.dart';
import 'package:app/l10n/generated/app_localizations.dart';
import 'package:app/passenger/screens/feedback_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('shows rating controls when there is no recent trip', (
    tester,
  ) async {
    await tester.pumpWidget(const _FeedbackHarness(trips: []));
    await tester.pumpAndSettle();

    expect(find.text('There are no recent trips to rate.'), findsOneWidget);
    expect(find.byIcon(Icons.star_border), findsNWidgets(5));
    expect(find.byType(TextField), findsOneWidget);
    final scaffoldContext = tester.element(find.byType(Scaffold).first);
    expect(
      Theme.of(scaffoldContext).scaffoldBackgroundColor,
      AppColors.scaffoldLight,
    );
    final noTripsContext = tester.element(
      find.text('There are no recent trips to rate.'),
    );
    expect(
      DefaultTextStyle.of(noTripsContext).style.color,
      AppColors.textOnCard,
    );

    final saveButton = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Save feedback'),
    );
    expect(saveButton.onPressed, isNull);
  });

  testWidgets('selects the latest real trip in the trip dropdown', (
    tester,
  ) async {
    final latestTrip = RecentTrip(
      fromId: 'from',
      toId: 'to',
      fromName: 'Central',
      toName: 'Garden',
      usedAt: DateTime(2026, 11, 26),
    );
    await tester.pumpWidget(_FeedbackHarness(trips: [latestTrip]));
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('feedback-trip-selector')),
      findsOneWidget,
    );
    expect(find.text('Central → Garden'), findsOneWidget);
  });
}

class _FeedbackHarness extends StatelessWidget {
  const _FeedbackHarness({required this.trips});

  final List<RecentTrip> trips;

  @override
  Widget build(BuildContext context) {
    return ProviderScope(
      overrides: [
        recentTripsProvider.overrideWith(() => _RecentTripsNotifier(trips)),
        stationsProvider.overrideWith((ref) async => const <Station>[]),
        transitDatasetProvider.overrideWith(
          (ref) async => TransitDataset(
            meta: const TransitMeta(
              schemaVersion: '1',
              datasetId: 'test',
              generatedAt: '2026-11-26T00:00:00Z',
              sources: [],
              stationCount: 0,
              lineCount: 0,
              routeCount: 0,
            ),
            stations: const [],
            lines: const [],
            routes: const [],
          ),
        ),
      ],
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: AppTheme.lightTheme,
        home: const FeedbackScreen(),
      ),
    );
  }
}

class _RecentTripsNotifier extends RecentTripsNotifier {
  _RecentTripsNotifier(this.trips);

  final List<RecentTrip> trips;

  @override
  List<RecentTrip> build() => trips;
}
