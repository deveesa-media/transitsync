import 'dart:convert';

import 'calendar.dart';

class PatternEntry {
  const PatternEntry({
    required this.fromStationId,
    required this.toStationId,
    required this.slot,
    required this.count,
    required this.lastSeen,
  });

  final String fromStationId;
  final String toStationId;
  final HourSlot slot;
  final int count;
  final DateTime lastSeen;

  Map<String, Object> toJson() => {
    'fromStationId': fromStationId,
    'toStationId': toStationId,
    'hourSlot': slot.name,
    'count': count,
    'lastSeen': lastSeen.toUtc().toIso8601String(),
  };
}

class PatternCore {
  const PatternCore();

  static const storageKey = 'transitsync.ai_patterns.v1';
  static const optInKey = 'transitsync.ai_patterns_opt_in';

  static List<PatternEntry> parseEntries(Object? raw) {
    if (raw is! List) return const [];
    final entries = <PatternEntry>[];
    for (final item in raw) {
      if (item is! Map) continue;
      final from = item['fromStationId'];
      final to = item['toStationId'];
      final slotName = item['hourSlot'];
      final count = item['count'];
      final lastSeen = item['lastSeen'];
      if (from is! String ||
          to is! String ||
          slotName is! String ||
          count is! int ||
          count < 1 ||
          lastSeen is! String) {
        continue;
      }
      final slot = HourSlot.values.where((value) => value.name == slotName);
      final seen = DateTime.tryParse(lastSeen);
      if (slot.isEmpty || seen == null) continue;
      entries.add(
        PatternEntry(
          fromStationId: from,
          toStationId: to,
          slot: slot.first,
          count: count,
          lastSeen: seen,
        ),
      );
    }
    return entries;
  }

  static List<PatternEntry> parseJson(String? raw) {
    if (raw == null || raw.isEmpty) return const [];
    try {
      return parseEntries(jsonDecode(raw));
    } on FormatException {
      return const [];
    } on TypeError {
      return const [];
    }
  }

  static List<PatternEntry> expire(
    List<PatternEntry> entries,
    DateTime now, {
    int days = 90,
  }) => entries
      .where((entry) => now.difference(entry.lastSeen).inDays <= days)
      .toList(growable: false);

  static List<PatternEntry> record({
    required List<PatternEntry> entries,
    required String fromStationId,
    required String toStationId,
    required HourSlot slot,
    required DateTime now,
  }) {
    final updated = expire(entries, now).toList();
    final index = updated.indexWhere(
      (entry) =>
          entry.fromStationId == fromStationId &&
          entry.toStationId == toStationId &&
          entry.slot == slot,
    );
    if (index < 0) {
      updated.add(
        PatternEntry(
          fromStationId: fromStationId,
          toStationId: toStationId,
          slot: slot,
          count: 1,
          lastSeen: now,
        ),
      );
    } else {
      final entry = updated[index];
      updated[index] = PatternEntry(
        fromStationId: entry.fromStationId,
        toStationId: entry.toStationId,
        slot: entry.slot,
        count: entry.count + 1,
        lastSeen: now,
      );
    }
    return updated;
  }

  static bool isFrequent(
    List<PatternEntry> entries, {
    required String fromStationId,
    required String toStationId,
    required HourSlot slot,
    required DateTime now,
  }) {
    for (final entry in expire(entries, now)) {
      if (entry.fromStationId == fromStationId &&
          entry.toStationId == toStationId &&
          entry.slot == slot) {
        return entry.count >= 3;
      }
    }
    return false;
  }

  static String exportJson(List<PatternEntry> entries) =>
      jsonEncode(entries.map((entry) => entry.toJson()).toList());
}
