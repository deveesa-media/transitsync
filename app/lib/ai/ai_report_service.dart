import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'ai_report.dart';

class AiReportService {
  const AiReportService(this._preferences);

  static const storageKey = 'passenger.ai_reports.v1';

  final SharedPreferences _preferences;

  List<AiReport> load() {
    final raw = _preferences.getString(storageKey);
    if (raw == null || raw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      final reports = <AiReport>[];
      for (final item in decoded) {
        if (item is! Map) continue;
        final trainId = item['trainId'];
        final delay = item['reportedDelay'];
        final createdAt = item['createdAt'];
        if (trainId is! String ||
            trainId.isEmpty ||
            delay is! int ||
            delay < 0 ||
            createdAt is! String) {
          continue;
        }
        final date = DateTime.tryParse(createdAt);
        if (date == null) continue;
        final crowding = item['crowding'];
        reports.add(
          AiReport(
            trainId: trainId,
            createdAt: date,
            reportedDelay: delay,
            crowding: crowding is String ? crowding : null,
          ),
        );
      }
      return reports;
    } on FormatException {
      return const [];
    } on TypeError {
      return const [];
    }
  }

  Future<void> save(AiReport report) async {
    final reports = load();
    reports.add(report);
    await _preferences.setString(
      storageKey,
      jsonEncode(reports.map((item) => item.toJson()).toList()),
    );
  }
}
