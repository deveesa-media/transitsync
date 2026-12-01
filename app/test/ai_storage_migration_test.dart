import 'dart:convert';

import 'package:app/ai/ai_report_service.dart';
import 'package:app/ai/feedback_migration.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('migrates old feedback without deleting legacy rows', () async {
    SharedPreferences.setMockInitialValues({
      FeedbackReportMigration.legacyStorageKey: jsonEncode([
        {
          'trip_id': 'old-trip',
          'created_at': '2026-12-03T08:00:00.000Z',
          'issue': 'crowded',
        },
      ]),
    });
    final preferences = await SharedPreferences.getInstance();
    await FeedbackReportMigration(preferences).migrate();

    final reports = AiReportService(preferences).load();
    expect(reports, hasLength(1));
    expect(reports.first.trainId, 'old-trip');
    expect(reports.first.crowding, 'high');
  });

  test('corrupted ai reports are ignored', () async {
    SharedPreferences.setMockInitialValues({
      AiReportService.storageKey: '{garbage',
    });
    final preferences = await SharedPreferences.getInstance();
    expect(AiReportService(preferences).load(), isEmpty);
  });
}
