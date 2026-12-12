import 'dart:convert';

import 'package:app/core/models/transit_data.dart';
import 'package:app/core/providers/journey_planner_provider.dart';
import 'package:app/core/services/journey_planner.dart';
import 'package:app/passenger/screens/ai_chat_screen.dart';
import 'package:app/services/ai_service.dart';
import 'package:app/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  testWidgets(
    'Arabic, French, and German requests are answered fully offline',
    (tester) async {
      var requestCount = 0;
      final client = MockClient((_) async {
        requestCount++;
        return http.Response('{}', 200);
      });
      final planner = JourneyPlanner.fromMaster(
        {
          'journey_routes': [
            {
              'id': 'minya-assiut',
              'from_station_id': 'minya',
              'to_station_id': 'assiut',
              'mode': 'train',
              'line': 'Test train',
              'price_egp': 25,
              'duration_minutes': 45,
              'first_trip': '06:00',
              'last_trip': '20:00',
              'frequency_minutes': 30,
              'verification_status': 'verified',
              'source_ref': 'test data',
            },
          ],
        },
        datasetOverride: TransitDataset(
          stations: const [
            TransitStation(
              id: 'minya',
              nameAr: 'المنيا',
              nameEn: 'Minya',
              city: 'Minya',
              country: 'EG',
              lat: 28,
              lng: 30,
              types: [TransportType.train],
              source: DataSource.unknown,
            ),
            TransitStation(
              id: 'assiut',
              nameAr: 'أسيوط',
              nameEn: 'Assiut',
              city: 'Assiut',
              country: 'EG',
              lat: 27,
              lng: 31,
              types: [TransportType.train],
              source: DataSource.unknown,
            ),
          ],
          lines: const [],
          routes: const [],
        ),
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            journeyPlannerProvider.overrideWith((ref) async => planner),
          ],
          child: MaterialApp(
            locale: const Locale('ar'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: AiChatScreen(
              aiService: AiService(
                client: client,
                tripsBaseUri: Uri.parse('http://127.0.0.1:8001'),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const ValueKey('ai-chat-input')),
        'عايز اروح من المنيا لأسيوط بسرعة ورخيص',
      );
      await tester.tap(find.byKey(const ValueKey('ai-chat-send')));
      await tester.pumpAndSettle();

      expect(requestCount, 0);
      expect(find.textContaining('المنيا'), findsWidgets);
      expect(find.textContaining('أسيوط'), findsWidgets);
      expect(find.textContaining('التفضيل: سريع ورخيص'), findsOneWidget);

      for (final question in [
        'Je veux aller de Minya à Assiout rapidement',
        'Ich will von Minya nach Assiut schnell',
      ]) {
        await tester.enterText(
          find.byKey(const ValueKey('ai-chat-input')),
          question,
        );
        await tester.tap(find.byKey(const ValueKey('ai-chat-send')));
        await tester.pumpAndSettle();
        expect(find.textContaining('المنيا'), findsWidgets);
        expect(find.textContaining('أسيوط'), findsWidgets);
        expect(find.textContaining('التفضيل: الأسرع'), findsWidgets);
        final localizations = AppLocalizations.of(
          tester.element(find.byType(AiChatScreen)),
        );
        expect(
          find.textContaining(
            localizations.aiChatRouteEndpoints('المنيا', 'أسيوط'),
          ),
          findsWidgets,
        );
        expect(
          requestCount,
          0,
          reason: 'Unexpected network request for: $question',
        );
      }

      await tester.enterText(
        find.byKey(const ValueKey('ai-chat-input')),
        'Minya to Assiut greenest',
      );
      await tester.tap(find.byKey(const ValueKey('ai-chat-send')));
      await tester.pumpAndSettle();
      expect(find.textContaining('التفضيل: الأقل انبعاثًا'), findsOneWidget);

      expect(requestCount, 0);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
      client.close();
    },
  );

  testWidgets('AI chat opens only on tap with a slide and fade transition', (
    tester,
  ) async {
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => Scaffold(
            body: TextButton(
              onPressed: () => context.push<void>('/ai-chat'),
              child: const Text('Open assistant'),
            ),
          ),
        ),
        GoRoute(
          path: '/ai-chat',
          pageBuilder: (context, state) => aiChatPage(state: state),
        ),
      ],
    );
    await tester.pumpWidget(
      MaterialApp.router(
        routerConfig: router,
        locale: const Locale('ar'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(AiChatScreen), findsNothing);
    await tester.tap(find.text('Open assistant'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 150));

    final fade = tester.widget<FadeTransition>(
      find
          .ancestor(
            of: find.byType(AiChatScreen),
            matching: find.byType(FadeTransition),
          )
          .first,
    );
    final slide = tester.widget<SlideTransition>(
      find
          .ancestor(
            of: find.byType(AiChatScreen),
            matching: find.byType(SlideTransition),
          )
          .first,
    );
    expect(fade.opacity.value, greaterThan(0));
    expect(fade.opacity.value, lessThan(1));
    expect(slide.position.value.dy, greaterThan(0));
    expect(slide.position.value.dy, lessThan(0.12));
    await tester.pumpAndSettle();

    router.pop();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 150));
    final closingFade = tester.widget<FadeTransition>(
      find
          .ancestor(
            of: find.byType(AiChatScreen),
            matching: find.byType(FadeTransition),
          )
          .first,
    );
    expect(closingFade.opacity.value, greaterThan(0));
    expect(closingFade.opacity.value, lessThan(1));
    await tester.pumpAndSettle();
    expect(find.byType(AiChatScreen), findsNothing);
    router.dispose();
  });

  testWidgets('city fields validate and open results for the selected route', (
    tester,
  ) async {
    final planner = JourneyPlanner.fromMaster(
      {
        'journey_routes': [
          {
            'id': 'minya-assiut',
            'from_station_id': 'minya',
            'to_station_id': 'assiut',
            'mode': 'train',
            'line': 'Test train',
            'price_egp': 25,
            'duration_minutes': 45,
            'first_trip': '06:00',
            'last_trip': '20:00',
            'frequency_minutes': 30,
            'verification_status': 'verified',
            'source_ref': 'test data',
          },
        ],
      },
      datasetOverride: TransitDataset(
        stations: const [
          TransitStation(
            id: 'minya',
            nameAr: 'المنيا',
            nameEn: 'Minya',
            city: 'Minya',
            country: 'EG',
            lat: 28,
            lng: 30,
            types: [TransportType.train],
            source: DataSource.unknown,
          ),
          TransitStation(
            id: 'assiut',
            nameAr: 'أسيوط',
            nameEn: 'Assiut',
            city: 'Assiut',
            country: 'EG',
            lat: 27,
            lng: 31,
            types: [TransportType.train],
            source: DataSource.unknown,
          ),
        ],
        lines: const [],
        routes: const [],
      ),
    );
    final router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (context, state) => const AiChatScreen()),
        GoRoute(
          path: '/search/results',
          builder: (context, state) => Scaffold(
            body: Text(
              '${state.uri.queryParameters['from']}|'
              '${state.uri.queryParameters['to']}',
            ),
          ),
        ),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          journeyPlannerProvider.overrideWith((ref) async => planner),
        ],
        child: MaterialApp.router(
          routerConfig: router,
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
    await tester.pumpAndSettle();

    final fromRect = tester.getRect(find.byKey(const ValueKey('ai-chat-from')));
    final toRect = tester.getRect(find.byKey(const ValueKey('ai-chat-to')));
    expect(toRect.top - fromRect.bottom, 16);
    await tester.tap(find.byKey(const ValueKey('ai-chat-route-submit')));
    await tester.pumpAndSettle();
    expect(find.text('Please select From and To'), findsOneWidget);

    await tester.enterText(find.byKey(const ValueKey('ai-chat-from')), 'Minya');
    await tester.enterText(find.byKey(const ValueKey('ai-chat-to')), 'Assiut');
    await tester.tap(find.byKey(const ValueKey('ai-chat-route-submit')));
    await tester.pumpAndSettle();

    expect(find.text('minya|assiut'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    router.dispose();
  });

  testWidgets('does not show unverified route metrics', (tester) async {
    final client = MockClient(
      (_) async => http.Response(
        '{"status":"unavailable","schedules":[]}',
        200,
        headers: const {'content-type': 'application/json'},
      ),
    );
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('ar'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: AiChatScreen(
          aiService: AiService(
            client: client,
            tripsBaseUri: Uri.parse('http://127.0.0.1:8001'),
          ),
        ),
      ),
    );

    await tester.enterText(
      find.byKey(const ValueKey('ai-chat-input')),
      'عايز اروح من الشهداء لمصر الجديدة',
    );
    await tester.tap(find.byKey(const ValueKey('ai-chat-send')));
    await tester.pumpAndSettle();

    expect(
      find.textContaining('لا أملك مواعيد موثقة لهذا المسار.'),
      findsOneWidget,
    );
    expect(find.textContaining('المحطات:'), findsNothing);
    expect(find.textContaining('المدة:'), findsNothing);
    expect(find.textContaining('الخط M2'), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
    client.close();
  });

  testWidgets('shows the Arabic unavailable-server message', (tester) async {
    final client = MockClient(
      (_) async => throw http.ClientException('Connection refused'),
    );
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('ar'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: AiChatScreen(
          aiService: AiService(
            client: client,
            tripsBaseUri: Uri.parse('http://127.0.0.1:8001'),
          ),
        ),
      ),
    );

    await tester.enterText(
      find.byKey(const ValueKey('ai-chat-input')),
      'من الشهداء إلى مصر الجديدة',
    );
    await tester.tap(find.byKey(const ValueKey('ai-chat-send')));
    await tester.pumpAndSettle();

    expect(
      find.textContaining('تعذر تحميل بيانات الرحلات دون اتصال بالإنترنت.'),
      findsOneWidget,
    );
    await tester.pumpWidget(const SizedBox.shrink());
    client.close();
  });

  testWidgets('uses the previous route for a concise fare follow-up', (
    tester,
  ) async {
    final requests = <Uri>[];
    final client = MockClient((request) async {
      requests.add(request.url);
      return http.Response(
        request.url.path == '/api/trips/compare'
            ? '{"status":"unavailable","modes":[],"recommendation":null}'
            : '{"status":"unavailable","schedules":[]}',
        200,
        headers: const {'content-type': 'application/json'},
      );
    });

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('ar'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: AiChatScreen(
          aiService: AiService(
            client: client,
            tripsBaseUri: Uri.parse('http://localhost:8001'),
          ),
        ),
      ),
    );
    await tester.enterText(
      find.byKey(const ValueKey('ai-chat-input')),
      'من مغاغه لمطاي',
    );
    await tester.tap(find.byKey(const ValueKey('ai-chat-send')));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const ValueKey('ai-chat-input')),
      'كام الأجرة؟',
    );
    await tester.tap(find.byKey(const ValueKey('ai-chat-send')));
    await tester.pumpAndSettle();

    expect(requests, hasLength(4));
    expect(requests[2].queryParameters['from'], 'مغاغة');
    expect(requests[2].queryParameters['to'], 'مطاي');
    expect(
      find.textContaining('لا أملك مواعيد موثقة لهذا المسار.'),
      findsNWidgets(2),
    );
    await tester.pumpWidget(const SizedBox.shrink());
    client.close();
  });

  testWidgets('sends an actual-arrival report for a verified schedule', (
    tester,
  ) async {
    var reportCount = 0;
    final client = MockClient((request) async {
      if (request.url.path == '/api/trips/compare') {
        return http.Response(
          '{"status":"unavailable","modes":[],"recommendation":null}',
          200,
          headers: const {'content-type': 'application/json'},
        );
      }
      if (request.url.path == '/api/trips/next') {
        return http.Response(
          '''
          {"status":"available","schedules":[{
            "id":"schedule-verified-1",
            "from_code":"الشهداء",
            "to_code":"مصر الجديدة",
            "departure_at":"2025-11-30T12:00:00Z",
            "arrival_at":"2025-11-30T12:27:00Z",
            "verified":true,
            "source_url":"https://official.example/schedule"
          }]}
          ''',
          200,
          headers: const {'content-type': 'application/json'},
        );
      }
      if (request.url.path == '/api/ai/prediction') {
        return http.Response(
          '{"model":"${AiService.modelIdentity}",'
          '"model_type":"rule_based_not_lstm",'
          '"status":"unavailable","reason":"insufficient_recent_actual_reports"}',
          200,
          headers: const {'content-type': 'application/json'},
        );
      }
      expect(request.url.path, '/api/ai/report');
      expect(request.method, 'POST');
      expect(
        (jsonDecode(request.body) as Map<String, dynamic>)['schedule_id'],
        'schedule-verified-1',
      );
      reportCount++;
      return http.Response(
        '{"status":"stored"}',
        201,
        headers: const {'content-type': 'application/json'},
      );
    });

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('ar'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: AiChatScreen(
          aiService: AiService(
            client: client,
            tripsBaseUri: Uri.parse('https://transit.example'),
          ),
        ),
      ),
    );

    await tester.enterText(
      find.byKey(const ValueKey('ai-chat-input')),
      'من الشهداء إلى مصر الجديدة',
    );
    await tester.tap(find.byKey(const ValueKey('ai-chat-send')));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('ai-arrival-report-schedule-verified-1')),
      findsOneWidget,
    );

    await tester.tap(
      find.byKey(const ValueKey('ai-arrival-report-schedule-verified-1')),
    );
    await tester.pumpAndSettle();

    expect(reportCount, 1);
    expect(find.text('شكرًا، تم إرسال بلاغ الوصول الفعلي.'), findsWidgets);
    await tester.pumpWidget(const SizedBox.shrink());
    client.close();
  });

  testWidgets('submits the entered delay minutes for a verified schedule', (
    tester,
  ) async {
    Map<String, dynamic>? submittedReport;
    final client = MockClient((request) async {
      if (request.url.path == '/api/trips/compare') {
        return http.Response(
          '{"status":"unavailable","modes":[],"recommendation":null}',
          200,
          headers: const {'content-type': 'application/json'},
        );
      }
      if (request.url.path == '/api/trips/next') {
        return http.Response(
          '''
          {"status":"available","schedules":[{
            "id":"schedule-delay-1",
            "from_code":"الشهداء",
            "to_code":"مصر الجديدة",
            "departure_at":"2025-11-30T12:00:00Z",
            "arrival_at":"2025-11-30T12:27:00Z",
            "verified":true,
            "source_url":"https://official.example/schedule"
          }]}
          ''',
          200,
          headers: const {'content-type': 'application/json'},
        );
      }
      if (request.url.path == '/api/ai/prediction') {
        return http.Response(
          '{"model":"${AiService.modelIdentity}",'
          '"model_type":"rule_based_not_lstm",'
          '"status":"unavailable","reason":"insufficient_recent_actual_reports"}',
          200,
          headers: const {'content-type': 'application/json'},
        );
      }
      expect(request.url.path, '/api/ai/report');
      submittedReport = jsonDecode(request.body) as Map<String, dynamic>;
      return http.Response(
        '{"status":"stored"}',
        201,
        headers: const {'content-type': 'application/json'},
      );
    });

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('ar'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: AiChatScreen(
          aiService: AiService(
            client: client,
            tripsBaseUri: Uri.parse('https://transit.example'),
          ),
        ),
      ),
    );

    await tester.enterText(
      find.byKey(const ValueKey('ai-chat-input')),
      'من الشهداء إلى مصر الجديدة',
    );
    await tester.tap(find.byKey(const ValueKey('ai-chat-send')));
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const ValueKey('ai-delay-report-schedule-delay-1')),
    );
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const ValueKey('ai-delay-minutes')),
      '10',
    );
    await tester.tap(find.text('إرسال البلاغ'));
    await tester.pumpAndSettle();

    expect(submittedReport, {
      'schedule_id': 'schedule-delay-1',
      'report_type': 'delay',
      'delay_minutes': 10,
    });
    expect(find.text('شكرًا، تم إرسال بلاغ التأخير.'), findsWidgets);
    await tester.pumpWidget(const SizedBox.shrink());
    client.close();
  });
}
