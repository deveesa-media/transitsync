import 'package:app/core/models/local_transit_data.dart';
import 'package:app/core/models/localized_text.dart';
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

    expect(find.text('Feedback is sent to admin.'), findsOneWidget);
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

  testWidgets('rating form labels follow the active theme in both modes', (
    tester,
  ) async {
    const from = Station(
      id: 'feedback-from',
      name: LocalizedText({'ar': 'القاهرة'}),
      governorateId: 'cairo',
    );
    const to = Station(
      id: 'feedback-to',
      name: LocalizedText({'ar': 'الجيزة'}),
      governorateId: 'giza',
    );
    final trip = RecentTrip(
      fromId: from.id,
      toId: to.id,
      fromName: from.name.of('ar'),
      toName: to.name.of('ar'),
      usedAt: DateTime(2026, 11, 26),
    );

    for (final theme in [AppTheme.lightTheme, AppTheme.darkTheme]) {
      await tester.pumpWidget(
        _FeedbackHarness(
          trips: [trip],
          stations: const [from, to],
          theme: theme,
          locale: const Locale('ar'),
        ),
      );
      await tester.pumpAndSettle();

      final l10n = AppLocalizations.of(
        tester.element(find.byType(FeedbackScreen)),
      );
      for (final label in [
        l10n.feedbackIntro,
        l10n.feedbackChooseTrip,
        l10n.feedbackRating,
        l10n.feedbackDriverQuestion,
        l10n.feedbackIssueQuestion,
        l10n.feedbackLocalNotice,
      ]) {
        final finder = find.text(label).first;
        expect(finder, findsOneWidget, reason: label);
        final element = tester.element(finder);
        final color = _resolvedTextColor(element);

        expect(color, theme.colorScheme.onSurface, reason: label);
        expect(
          color!.computeLuminance(),
          theme.brightness == Brightness.dark
              ? greaterThan(0.75)
              : lessThan(0.15),
          reason: label,
        );
      }
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets(
    'dark empty rating screen renders the reported labels in light text',
    (tester) async {
      await tester.pumpWidget(
        _FeedbackHarness(
          trips: [],
          theme: AppTheme.darkTheme,
          locale: const Locale('ar'),
        ),
      );
      await tester.pumpAndSettle();

      final l10n = AppLocalizations.of(
        tester.element(find.byType(FeedbackScreen)),
      );
      final labels = [
        l10n.feedbackIntro,
        l10n.feedbackChooseTrip,
        l10n.feedbackNoRecentTrips,
        l10n.feedbackRating,
        l10n.feedbackLocalNotice,
      ];
      for (final label in labels) {
        final element = tester.element(find.text(label).first);
        final color = _resolvedTextColor(element);
        debugPrint('Feedback text "$label" resolves to $color');
        expect(color, AppTheme.darkTheme.colorScheme.onSurface, reason: label);
        expect(color!.computeLuminance(), greaterThan(0.75), reason: label);
      }

      for (final element in tester.elementList(
        find.descendant(
          of: find.byType(FeedbackScreen),
          matching: find.byType(Text),
        ),
      )) {
        final text = element.widget as Text;
        debugPrint(
          'Feedback Text "${text.data}" resolves to ${_resolvedTextColor(element)}',
        );
      }
      expect(tester.takeException(), isNull);
    },
  );
}

Color? _resolvedTextColor(Element element) {
  final text = element.widget as Text;
  final style = text.style;
  if (style == null) return DefaultTextStyle.of(element).style.color;
  if (!style.inherit) return style.color;
  return style.color ?? DefaultTextStyle.of(element).style.color;
}

class _FeedbackHarness extends StatelessWidget {
  const _FeedbackHarness({
    required this.trips,
    this.stations = const [],
    this.theme,
    this.locale = const Locale('en'),
  });

  final List<RecentTrip> trips;
  final List<Station> stations;
  final ThemeData? theme;
  final Locale locale;

  @override
  Widget build(BuildContext context) {
    return ProviderScope(
      overrides: [
        recentTripsProvider.overrideWith(() => _RecentTripsNotifier(trips)),
        stationsProvider.overrideWith((ref) async => stations),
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
        locale: locale,
        theme: theme ?? AppTheme.lightTheme,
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
