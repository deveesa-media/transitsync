import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'ai_report.dart';
import 'ai_report_service.dart';

class FeedbackReportMigration {
  const FeedbackReportMigration(this._preferences);

  static const legacyStorageKey = 'passenger.feedbackQueue.v1';

  final SharedPreferences _preferences;

  Future<void> migrate() async {
    final raw = _preferences.getString(legacyStorageKey);
    if (raw == null || raw.isEmpty) return;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return;
      final existing = AiReportService(_preferences).load();
      final migrated = <AiReport>[...existing];
      for (final item in decoded) {
        if (item is! Map) continue;
        final tripId = item['trip_id'];
        final createdAt = item['created_at'];
        final issue = item['issue'];
        if (tripId is! String || createdAt is! String || issue is! String) {
          continue;
        }
        final date = DateTime.tryParse(createdAt);
        if (date == null) continue;
        migrated.add(
          AiReport(
            trainId: tripId,
            createdAt: date,
            reportedDelay: 0,
            crowding: issue == 'crowded' ? 'high' : null,
          ),
        );
      }
      await _preferences.setString(
        AiReportService.storageKey,
        jsonEncode(migrated.map((report) => report.toJson()).toList()),
      );
    } on FormatException {
      return;
    } on TypeError {
      return;
    }
  }
}
