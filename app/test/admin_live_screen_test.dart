import 'dart:async';

import 'package:app/admin/admin_live_service.dart';
import 'package:app/admin/screens/admin_shell.dart';
import 'package:app/admin/screens/overview_screen.dart';
import 'package:app/core/models/rating_record.dart';
import 'package:app/core/providers/admin_live_provider.dart';
import 'package:app/core/providers/admin_ratings_provider.dart';
import 'package:app/core/providers/settings_provider.dart';
import 'package:app/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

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

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(preferences),
          adminLiveEventsProvider.overrideWith((ref) => Stream.value([event])),
          adminAiReportsProvider.overrideWith((ref) async => [report]),
          adminRatingsProvider.overrideWith((ref) async => <RatingRecord>[]),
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

    expect(find.text('بلاغ رحلة جديد'), findsOneWidget);
    expect(find.text('جديد'), findsOneWidget);
    expect(find.text('تأخير مُبلغ عنه: مغاغة → القاهرة'), findsOneWidget);
    expect(find.text('التأخير مستمر'), findsOneWidget);
    expect(find.byType(Badge), findsOneWidget);
    expect(
      tester.widget<Badge>(find.byType(Badge)).backgroundColor,
      Colors.red,
    );
  });

  testWidgets('new Minya rating appears on the live admin overview', (
    tester,
  ) async {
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
          sharedPreferencesProvider.overrideWithValue(preferences),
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
    expect(find.byType(Badge), findsOneWidget);
    expect(
      tester.widget<Badge>(find.byType(Badge)).backgroundColor,
      Colors.red,
    );
  });
}
