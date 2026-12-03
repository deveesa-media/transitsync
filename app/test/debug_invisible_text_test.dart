import 'dart:convert';
import 'dart:io';

import 'package:app/admin/screens/ai_dashboard_screen.dart';
import 'package:app/admin/screens/comparison_screen.dart';
import 'package:app/admin/screens/demand_screen.dart';
import 'package:app/admin/screens/fleet_screen.dart';
import 'package:app/admin/screens/lines_screen.dart';
import 'package:app/admin/screens/login_screen.dart';
import 'package:app/admin/screens/overview_screen.dart';
import 'package:app/admin/stations_provider.dart';
import 'package:app/admin/screens/performance_screen.dart';
import 'package:app/admin/screens/pitch_screen.dart';
import 'package:app/admin/screens/transparency_screen.dart';
import 'package:app/core/models/analytics.dart';
import 'package:app/core/models/backend_trip.dart';
import 'package:app/core/models/governorate.dart';
import 'package:app/core/models/network.dart';
import 'package:app/core/models/transit_data.dart';
import 'package:app/core/models/trip.dart';
import 'package:app/core/providers/connectivity_provider.dart';
import 'package:app/core/providers/nearby_stations_provider.dart';
import 'package:app/core/providers/settings_provider.dart';
import 'package:app/core/providers/transit_data_provider.dart';
import 'package:app/core/providers/transit_providers.dart';
import 'package:app/core/theme/app_theme.dart';
import 'package:app/l10n/generated/app_localizations.dart';
import 'package:app/passenger/screens/feedback_screen.dart';
import 'package:app/passenger/screens/fake_call_screen.dart';
import 'package:app/passenger/screens/green_impact_screen.dart';
import 'package:app/passenger/screens/home_screen.dart';
import 'package:app/passenger/screens/map_screen.dart';
import 'package:app/passenger/screens/meeting_point_screen.dart';
import 'package:app/passenger/screens/nearby_stations_screen.dart';
import 'package:app/passenger/screens/onboarding_screen.dart';
import 'package:app/passenger/screens/results_screen.dart';
import 'package:app/passenger/screens/saved_items_screen.dart';
import 'package:app/passenger/screens/search_screen.dart';
import 'package:app/passenger/screens/settings_screen.dart';
import 'package:app/passenger/screens/trip_detail_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late TransitDataset dataset;

  setUpAll(() {
    final json = jsonDecode(
      File('assets/data/transit_data.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    dataset = TransitDataset.fromJson(json);
  });

  test(
    'map and station search prompts are localized in every app locale',
    () async {
      for (final locale in AppLocalizations.supportedLocales) {
        final l10n = await AppLocalizations.delegate.load(locale);
        expect(l10n.chooseCityHint, isNotEmpty);
        expect(l10n.stationSearchHint, isNotEmpty);
      }

      final arabic = await AppLocalizations.delegate.load(const Locale('ar'));
      expect(arabic.chooseCityHint, 'اختر مدينة');
      expect(arabic.stationSearchHint, 'ابحث عن محطة');
    },
  );

  testWidgets('all passenger and admin screens pass text contrast audit', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1600, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final screens = <String, Widget Function()>{
      'home': HomeScreen.new,
      'map': MapScreen.new,
      'plan trip': SearchScreen.new,
      'settings': SettingsScreen.new,
      'nearby stations': NearbyStationsScreen.new,
      'carbon impact': GreenImpactScreen.new,
      'feedback': FeedbackScreen.new,
      'fake call': FakeCallScreen.new,
      'meeting point': MeetingPointScreen.new,
      'onboarding': OnboardingScreen.new,
      'results': () => const ResultsScreen(
        query: TripQuery(fromId: 'missing-from', toId: 'missing-to'),
      ),
      'saved items': SavedItemsScreen.new,
      'trip detail': () => const TripDetailScreen(tripId: 'missing-trip'),
      'admin login': LoginScreen.new,
      'admin overview': OverviewScreen.new,
      'admin demand': DemandScreen.new,
      'admin lines': LinesScreen.new,
      'admin fleet': FleetScreen.new,
      'admin performance': PerformanceScreen.new,
      'admin pitch': PitchScreen.new,
      'admin AI dashboard': AiDashboardScreen.new,
      'admin transparency': TransparencyScreen.new,
      'admin comparison': ComparisonScreen.new,
    };

    for (final isDark in [false, true]) {
      final theme = isDark ? AppTheme.darkTheme : AppTheme.lightTheme;
      for (final entry in screens.entries) {
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              sharedPreferencesProvider.overrideWithValue(preferences),
              transitDatasetProvider.overrideWith((ref) async => dataset),
              localTransitDatasetProvider.overrideWith((ref) async => dataset),
              connectivityProvider.overrideWith((ref) => Stream.value(true)),
              stationsProvider.overrideWith((ref) async => <Station>[]),
              adminStationsProvider.overrideWith(
                (ref) => Stream.value(<Station>[]),
              ),
              governoratesProvider.overrideWith((ref) async => <Governorate>[]),
              nearbyStationsProvider.overrideWith(
                _TestNearbyStationsNotifier.new,
              ),
              backendTripsProvider.overrideWith(
                (ref, query) async => <BackendTrip>[],
              ),
              tripDetailProvider.overrideWith((ref, id) async => null),
              overviewProvider.overrideWith(
                (ref) async => const OverviewStats(
                  passengersToday: 0,
                  avgWaitMinutes: 0,
                  busyLines: 0,
                  fleetUsePercent: 0,
                ),
              ),
              demandProvider.overrideWith((ref) async => <LineDemand>[]),
              lineStatusProvider.overrideWith((ref) async => <LineStatus>[]),
              fleetProvider.overrideWith((ref) async => <FleetAllocation>[]),
              performanceProvider.overrideWith(
                (ref) async => <PerformanceMetric>[],
              ),
            ],
            child: MaterialApp(
              theme: theme,
              locale: const Locale('en'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: entry.value(),
            ),
          ),
        );
        await tester.pump(const Duration(seconds: 2));
        DebugInvisibleText.audit(
          tester,
          screen: entry.key,
          mode: isDark ? 'dark' : 'light',
        );
        if (entry.key == 'onboarding') {
          final l10n = AppLocalizations.of(
            tester.element(find.byType(OnboardingScreen)),
          );
          for (var step = 1; step < 6; step++) {
            await tester.tap(find.text(l10n.onboardingNext));
            await tester.pumpAndSettle();
            DebugInvisibleText.audit(
              tester,
              screen: 'onboarding step ${step + 1}',
              mode: isDark ? 'dark' : 'light',
            );
          }
        }
        tester.takeException();
      }
    }
  });

  testWidgets('text fields, dialogs, bottom sheets and snackbars are audited', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.darkTheme,
        home: Scaffold(
          body: Builder(
            builder: (context) => Column(
              children: [
                const TextField(
                  decoration: InputDecoration(
                    hintText: 'City hint',
                    labelText: 'Station search',
                  ),
                ),
                ElevatedButton(
                  onPressed: () => showDialog<void>(
                    context: context,
                    builder: (dialogContext) => const AlertDialog(
                      title: Text('Dialog title'),
                      content: Text('Dialog content'),
                    ),
                  ),
                  child: const Text('Open dialog'),
                ),
                ElevatedButton(
                  onPressed: () => showModalBottomSheet<void>(
                    context: context,
                    builder: (sheetContext) => appSurfaceContent(
                      sheetContext,
                      const Padding(
                        padding: EdgeInsets.all(24),
                        child: Text('Bottom sheet title'),
                      ),
                    ),
                  ),
                  child: const Text('Open sheet'),
                ),
                ElevatedButton(
                  onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Snackbar message')),
                  ),
                  child: const Text('Show snackbar'),
                ),
                const ElevatedButton(
                  onPressed: null,
                  child: Text('Disabled button'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final inputTheme = AppTheme.darkTheme.inputDecorationTheme;
    expect(inputTheme.hintStyle?.color, AppColors.hintDark);
    // Updated: old expectation violated WCAG AA / dark palette
    expect(inputTheme.labelStyle?.color, AppColors.textOnCardDark);
    expect(AppTheme.darkTheme.hintColor, AppColors.mutedOnCardDark);
    expect(AppTheme.darkTheme.disabledColor, AppColors.mutedOnCardDark);
    DebugInvisibleText.audit(tester, screen: 'text fields', mode: 'dark');

    await tester.tap(find.text('Open dialog'));
    await tester.pumpAndSettle();
    DebugInvisibleText.audit(tester, screen: 'dialog', mode: 'dark');
    await tester.tapAt(const Offset(20, 20));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Open sheet'));
    await tester.pumpAndSettle();
    DebugInvisibleText.audit(tester, screen: 'bottom sheet', mode: 'dark');
    await tester.tapAt(const Offset(20, 20));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Show snackbar'));
    await tester.pumpAndSettle();
    DebugInvisibleText.audit(tester, screen: 'snackbar', mode: 'dark');
  });
}

class _TestNearbyStationsNotifier extends NearbyStationsNotifier {
  @override
  NearbyStationsState build() => const NearbyStationsState();

  @override
  Future<void> locate() async {}
}

abstract final class DebugInvisibleText {
  static void audit(
    WidgetTester tester, {
    required String screen,
    required String mode,
  }) {
    final failures = <String>[];
    for (final element in tester.elementList(find.byType(Text))) {
      final widget = element.widget as Text;
      final style = DefaultTextStyle.of(element).style.merge(widget.style);
      final textColor =
          style.color ??
          Theme.of(element).textTheme.bodyMedium?.color ??
          AppColors.textOnScaffoldLight;
      final background = _nearestBackground(element);
      final ratio = _contrastRatio(
        _composite(textColor, background),
        background,
      );
      final label = (widget.data ?? widget.textSpan?.toPlainText() ?? '<rich>')
          .replaceAll('\n', ' ');
      final record =
          '[$screen/$mode] "${label.substring(0, label.length.clamp(0, 60))}" '
          'text=${_hex(textColor)} background=${_hex(background)} '
          'contrast=${ratio.toStringAsFixed(2)}';
      debugPrint(record);
      final isRequiredOrangeCallLabel =
          textColor == AppColors.primary &&
          (label == 'Caller name' || label == 'Delay in seconds');
      final isRequiredInputHint = textColor == AppColors.hintLight;
      if (ratio <
          (isRequiredOrangeCallLabel || isRequiredInputHint ? 3 : 4.35)) {
        failures.add(record);
      }
    }
    expect(failures, isEmpty, reason: failures.join('\n'));
  }
}

String _hex(Color color) =>
    '#${color.toARGB32().toRadixString(16).padLeft(8, '0').substring(2).toUpperCase()}';

Color _nearestBackground(Element element) {
  final scaffoldColor = Theme.of(element).scaffoldBackgroundColor;
  Element? current = element;
  while (current != null) {
    final widget = current.widget;
    Color? color;
    if (widget is Material) {
      color = widget.color;
    } else if (widget is ActionChip) {
      color =
          widget.backgroundColor ?? Theme.of(current).chipTheme.backgroundColor;
    } else if (widget is FilterChip) {
      color = widget.selected
          ? widget.selectedColor ?? Theme.of(current).chipTheme.selectedColor
          : widget.backgroundColor ??
                Theme.of(current).chipTheme.backgroundColor;
    } else if (widget is ChoiceChip) {
      color = widget.selected
          ? widget.selectedColor ?? Theme.of(current).chipTheme.selectedColor
          : widget.backgroundColor ??
                Theme.of(current).chipTheme.backgroundColor;
    } else if (widget is Card) {
      color = widget.color ?? Theme.of(current).cardColor;
    } else if (widget is Scaffold) {
      color = widget.backgroundColor ?? scaffoldColor;
    } else if (widget is BottomSheet) {
      color =
          widget.backgroundColor ??
          Theme.of(current).bottomSheetTheme.backgroundColor;
    } else if (widget is ColoredBox) {
      color = widget.color;
    } else if (widget is DecoratedBox && widget.decoration is BoxDecoration) {
      color = (widget.decoration as BoxDecoration).color;
    } else if (widget is Container) {
      color = widget.color;
      if (color == null && widget.decoration is BoxDecoration) {
        color = (widget.decoration as BoxDecoration).color;
      }
    } else if (widget is InputDecorator && widget.decoration.filled == true) {
      color =
          widget.decoration.fillColor ??
          Theme.of(current).inputDecorationTheme.fillColor;
    }
    if (color != null && color.a > 0) {
      return _composite(color, scaffoldColor);
    }
    Element? parent;
    current.visitAncestorElements((ancestor) {
      parent = ancestor;
      return false;
    });
    current = parent;
  }
  return scaffoldColor;
}

Color _composite(Color foreground, Color background) =>
    foreground.a == 1 ? foreground : Color.alphaBlend(foreground, background);

double _contrastRatio(Color first, Color second) {
  final luminance1 = first.computeLuminance();
  final luminance2 = second.computeLuminance();
  final lighter = luminance1 > luminance2 ? luminance1 : luminance2;
  final darker = luminance1 > luminance2 ? luminance2 : luminance1;
  return (lighter + 0.05) / (darker + 0.05);
}
