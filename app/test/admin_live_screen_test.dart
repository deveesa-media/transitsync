import 'dart:async';

import 'package:app/admin/admin_live_service.dart';
import 'package:app/admin/admin_transit_catalog.dart';
import 'package:app/admin/screens/admin_shell.dart';
import 'package:app/admin/screens/overview_screen.dart';
import 'package:app/admin/screens/reports_screen.dart';
import 'package:app/admin/widgets/admin_page.dart';
import 'package:app/core/models/admin_transit_report.dart';
import 'package:app/core/models/admin_trip_feedback.dart';
import 'package:app/core/models/passenger_rating.dart';
import 'package:app/core/models/rating_record.dart';
import 'package:app/core/providers/admin_live_provider.dart';
import 'package:app/core/providers/admin_ratings_provider.dart';
import 'package:app/core/providers/firestore_transit_reports_provider.dart';
import 'package:app/core/providers/firestore_trip_feedback_provider.dart';
import 'package:app/core/providers/passenger_rating_provider.dart';
import 'package:app/core/providers/settings_provider.dart';
import 'package:app/admin/firestore_admin_provider.dart';
import 'package:app/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const catalog = AdminTransitCatalog(
    metrics: AdminTransitMetrics(
      stationCount: 973,
      trainPairCount: 625,
      verifiedFareCount: 6,
      verifiedCoordinateCount: 58,
      coordinateTarget: 221,
      todoManualCount: 125,
    ),
    stations: [],
    missingCoordinates: [],
  );

  testWidgets('Admin reports screen receives new Firestore reports live', (
    tester,
  ) async {
    final reports = StreamController<List<AdminTransitReport>>();
    addTearDown(reports.close);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          firestoreTransitReportsProvider.overrideWith((ref) => reports.stream),
        ],
        child: const MaterialApp(
          locale: Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: ReportsScreen(),
        ),
      ),
    );
    await tester.pump();

    final now = DateTime.utc(2026, 12, 1, 10);
    reports.add([
      AdminTransitReport(
        id: 'report-1',
        reportType: 'delay',
        scheduleId: 'schedule-1',
        delayMinutes: 10,
        submittedAt: now,
      ),
    ]);
    await tester.pump();
    expect(find.text('schedule-1'), findsOneWidget);

    reports.add([
      AdminTransitReport(
        id: 'report-1',
        reportType: 'delay',
        scheduleId: 'schedule-1',
        delayMinutes: 10,
        submittedAt: now,
      ),
      AdminTransitReport(
        id: 'report-2',
        reportType: 'arrival',
        scheduleId: 'schedule-2',
        submittedAt: now,
      ),
    ]);
    await tester.pump();
    expect(find.text('schedule-2'), findsOneWidget);
  });

  testWidgets('shows live report updates with a red new badge and note', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final timestamp = DateTime.utc(2026, 11, 30, 12);
    final event = AdminLiveEvent(
      id: 1,
      eventType: 'report.created',
      resource: 'ai_report',
      resourceId: 'report-1',
      occurredAt: timestamp,
      isLive: true,
    );
    final report = AdminAiReport(
      id: 'report-1',
      reportType: 'delay',
      fromCode: 'مغاغة',
      toCode: 'القاهرة',
      delayMinutes: 10,
      note: 'التأخير مستمر',
      reportedAt: timestamp,
    );
    final firestoreRating = AdminTripFeedback(
      documentId: 'trip-feedback-1',
      tripId: 'minya:cairo:123',
      tripName: 'المنيا → القاهرة',
      rating: 4,
      userName: 'rider@example.com',
      email: 'rider@example.com',
      note: 'رحلة جيدة',
      submittedAt: timestamp,
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          adminTransitCatalogProvider.overrideWith((ref) async => catalog),
          sharedPreferencesProvider.overrideWithValue(preferences),
          adminLiveServerConfiguredProvider.overrideWith((ref) => true),
          adminLiveEventsProvider.overrideWith((ref) => Stream.value([event])),
          adminAiReportsProvider.overrideWith((ref) async => [report]),
          adminRatingsProvider.overrideWith((ref) async => <RatingRecord>[]),
          firestoreTripFeedbackProvider.overrideWith(
            (ref) => Stream.value([firestoreRating]),
          ),
          firestoreAdminTripCountProvider.overrideWith((ref) async => 0),
        ],
        child: const MaterialApp(
          locale: Locale('ar'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: OverviewScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('بلاغات الرحلات والتأخير'), findsOneWidget);
    expect(find.text('جديد'), findsOneWidget);
    expect(find.text('تأخير مُبلغ عنه: مغاغة → القاهرة'), findsOneWidget);
    expect(find.text('التأخير مستمر'), findsOneWidget);
    expect(find.text('المنيا → القاهرة'), findsOneWidget);
    expect(find.textContaining('minya:cairo:123'), findsOneWidget);
    expect(find.textContaining('rider@example.com'), findsOneWidget);
    expect(find.textContaining('4/5'), findsOneWidget);
    expect(find.textContaining('رحلة جيدة'), findsOneWidget);
    expect(find.text('0'), findsOneWidget);
    expect(find.text('لا توجد بيانات مقارنة'), findsNothing);
    final liveRatingBadge = find.ancestor(
      of: find.text('جديد'),
      matching: find.byType(Badge),
    );
    expect(liveRatingBadge, findsOneWidget);
    final badge = tester.widget<Badge>(liveRatingBadge);
    expect(
      badge.backgroundColor,
      Theme.of(tester.element(liveRatingBadge)).colorScheme.error,
    );
  });

  testWidgets('new Minya rating appears on the live admin overview', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final events = StreamController<List<AdminLiveEvent>>();
    addTearDown(events.close);
    events.add(const []);
    final timestamp = DateTime.utc(2026, 11, 30, 12);
    final rating = RatingRecord(
      ratingId: 'minya-cairo-rating',
      tripId: 'minya:cairo',
      tripName: 'المنيا → القاهرة',
      rating: 1,
      notes: 'تأخير شديد',
      userId: 'user-1',
      createdAt: timestamp,
    );
    var ratingLoads = 0;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          adminTransitCatalogProvider.overrideWith((ref) async => catalog),
          sharedPreferencesProvider.overrideWithValue(preferences),
          adminLiveServerConfiguredProvider.overrideWith((ref) => true),
          adminLiveEventsProvider.overrideWith((ref) => events.stream),
          adminAiReportsProvider.overrideWith((ref) async => []),
          adminRatingsProvider.overrideWith((ref) async {
            ratingLoads++;
            return ratingLoads == 1 ? <RatingRecord>[] : [rating];
          }),
        ],
        child: const MaterialApp(
          locale: Locale('ar'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: AdminShell(location: '/overview', child: OverviewScreen()),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(BottomNavigationBar), findsNothing);
    expect(
      find.byKey(const ValueKey<String>('admin_web_header')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey<String>('admin_sidebar')), findsOneWidget);
    expect(
      tester.getSize(find.byKey(const ValueKey<String>('admin_sidebar'))).width,
      260,
    );
    expect(find.text('المحطات'), findsWidgets);
    expect(find.text('المنيا → القاهرة'), findsNothing);

    events.add([
      AdminLiveEvent(
        id: 2,
        eventType: 'rating.created',
        resource: 'rating',
        resourceId: rating.ratingId,
        occurredAt: timestamp,
        isLive: true,
      ),
    ]);
    await tester.pump();
    await tester.pumpAndSettle();

    expect(ratingLoads, greaterThanOrEqualTo(2));
    expect(find.text('المنيا → القاهرة'), findsOneWidget);
    expect(find.textContaining('تأخير شديد'), findsOneWidget);
    final liveRatingBadge = find.ancestor(
      of: find.text('جديد'),
      matching: find.byType(Badge),
    );
    expect(liveRatingBadge, findsOneWidget);
    final badge = tester.widget<Badge>(liveRatingBadge);
    expect(
      badge.backgroundColor,
      Theme.of(tester.element(liveRatingBadge)).colorScheme.error,
    );
  });

  testWidgets('Passenger Firestore rating appears in the Admin ratings list', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final rating = PassengerRating(
      id: 'passenger-demo-rating',
      from: 'Minya',
      to: 'Cairo',
      stars: 5,
      note: 'Test rating',
      createdAt: DateTime.utc(2026, 11, 30, 12),
      userId: 'demo',
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          adminTransitCatalogProvider.overrideWith((ref) async => catalog),
          sharedPreferencesProvider.overrideWithValue(preferences),
          adminLiveServerConfiguredProvider.overrideWith((ref) => false),
          adminPassengerRatingsProvider.overrideWith(
            (ref) => Stream.value([rating]),
          ),
          firestoreTripFeedbackProvider.overrideWith(
            (ref) => Stream.value(<AdminTripFeedback>[]),
          ),
        ],
        child: const MaterialApp(
          locale: Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: OverviewScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Ratings'), findsOneWidget);
    expect(find.text('Minya → Cairo'), findsOneWidget);
    expect(find.text('Test rating'), findsOneWidget);
    expect(find.text('Passenger: demo'), findsOneWidget);
    expect(find.text('5/5'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('unconfigured live server shows a neutral disabled notice', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          adminTransitCatalogProvider.overrideWith((ref) async => catalog),
          sharedPreferencesProvider.overrideWithValue(preferences),
          firestoreAdminTripCountProvider.overrideWith((ref) async => 0),
        ],
        child: const MaterialApp(
          locale: Locale('ar'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: AdminShell(location: '/overview', child: OverviewScreen()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final disabledMessage = AppLocalizations.of(
      tester.element(find.byType(OverviewScreen)),
    ).adminLiveUpdatesDisabled;
    final overviewNotices = find.text(disabledMessage);
    expect(overviewNotices, findsNWidgets(2));
    for (var index = 0; index < 2; index++) {
      final notice = overviewNotices.at(index);
      final element = tester.element(notice);
      expect(
        tester.widget<Text>(notice).style?.color,
        Theme.of(element).colorScheme.onSurfaceVariant,
      );
    }

    await tester.pumpWidget(
      ProviderScope(
        key: const ValueKey<String>('reports-screen-scope'),
        overrides: [sharedPreferencesProvider.overrideWithValue(preferences)],
        child: const MaterialApp(
          locale: Locale('ar'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: ReportsScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final reportsUnavailableMessage = AppLocalizations.of(
      tester.element(find.byType(ReportsScreen)),
    ).adminLiveFeedUnavailable;
    expect(find.text(reportsUnavailableMessage), findsOneWidget);
  });

  testWidgets('admin scroll viewport spans the screen and uses a thin thumb', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1920, 1080);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          locale: Locale('ar'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: AdminShell(
            location: '/overview',
            child: AdminPage(
              title: 'صفحة اختبار',
              children: [SizedBox(height: 1800)],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final pageScrollView = find.byType(SingleChildScrollView).first;
    expect(tester.getSize(pageScrollView).width, greaterThan(1200));
    expect(
      Directionality.of(tester.element(pageScrollView)),
      TextDirection.rtl,
    );

    final scrollbarTheme = Theme.of(tester.element(pageScrollView))
        .scrollbarTheme;
    expect(scrollbarTheme.thickness?.resolve({}), 4);
    expect(scrollbarTheme.trackVisibility?.resolve({}), isFalse);
    expect(
      scrollbarTheme.thumbColor?.resolve({}),
      isNot(Theme.of(tester.element(pageScrollView)).colorScheme.primary),
    );
  });
}
