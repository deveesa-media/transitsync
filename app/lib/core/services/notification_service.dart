import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:latlong2/latlong.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as timezone_data;
import 'package:timezone/timezone.dart' as timezone;
import 'package:workmanager/workmanager.dart';

import '../config/app_config.dart';
import '../data/feedback_repository.dart';
import '../models/backend_trip.dart';
import '../models/trip_feedback.dart';
import 'api_service.dart';
import 'feedback_alert_service.dart';
import 'local_transit_services.dart';
import '../../l10n/generated/app_localizations.dart';

class NotificationService {
  NotificationService._();

  static const enabledKey = 'notifications.enabled';
  static const reminderMinutesKey = 'notifications.reminderMinutes';
  static const _scheduledTripIdsKey = 'notifications.scheduledTripIds';
  static const _sentCrowdAlertsKey = 'notifications.sentCrowdAlerts';
  static const _backgroundTaskName = 'transitsync-alert-check';
  static const _backgroundUniqueName = 'transitsync-background-alerts';
  static const _channelId = 'transitsync_trip_alerts';
  static const _languagePreferenceKey = 'app_language';

  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  static bool _localPluginInitialized = false;
  static bool _workmanagerInitialized = false;
  static bool _backgroundChecksInitialized = false;

  static Future<void> initialize() async {
    await _initializeLocalPlugin();
    if (defaultTargetPlatform != TargetPlatform.android ||
        _backgroundChecksInitialized) {
      return;
    }
    await _initializeWorkmanager();
    await Workmanager().registerPeriodicTask(
      _backgroundUniqueName,
      _backgroundTaskName,
      frequency: const Duration(minutes: 15),
    );
    _backgroundChecksInitialized = true;
  }

  static Future<bool> requestPermissions() async {
    await initialize();
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (android == null) return true;
    final notificationsGranted = await android.requestNotificationsPermission();
    final exactAlarmsGranted = await android.requestExactAlarmsPermission();
    return notificationsGranted != false && exactAlarmsGranted != false;
  }

  static Future<void> cancelBackgroundChecks() async {
    if (defaultTargetPlatform != TargetPlatform.android) {
      return;
    }
    await _initializeWorkmanager();
    await Workmanager().cancelByUniqueName(_backgroundUniqueName);
    _backgroundChecksInitialized = false;
  }

  static Future<void> _initializeWorkmanager() async {
    if (_workmanagerInitialized) return;
    await Workmanager().initialize(notificationTaskDispatcher);
    _workmanagerInitialized = true;
  }

  static Future<void> syncTripReminders({
    required SharedPreferences preferences,
    required List<BackendTrip> trips,
  }) async {
    final l10n = _localizations(preferences);
    final previousIds =
        preferences.getStringList(_scheduledTripIdsKey) ?? const <String>[];
    if (preferences.getBool(enabledKey) != true) {
      if (previousIds.isEmpty) return;
      await _initializeLocalPlugin();
      for (final id in previousIds) {
        await _plugin.cancel(int.parse(id));
      }
      await _saveStringList(preferences, _scheduledTripIdsKey, const []);
      return;
    }

    await _initializeLocalPlugin();
    final minutes = reminderMinutes(preferences);
    final now = DateTime.now();
    final nextIds = <int>{};
    for (final trip in trips) {
      final departureTime = trip.departureTime;
      if (departureTime == null) continue;
      final parts = departureTime.split(':');
      if (parts.length != 2) continue;
      final hour = int.tryParse(parts[0]);
      final minute = int.tryParse(parts[1]);
      if (hour == null || minute == null || hour > 23 || minute > 59) continue;

      for (var dayOffset = 0; dayOffset < 7; dayOffset++) {
        final departure = DateTime(
          now.year,
          now.month,
          now.day + dayOffset,
          hour,
          minute,
        );
        if (!departure.isAfter(now)) continue;
        final reminder = departure.subtract(Duration(minutes: minutes));
        if (!reminder.isAfter(now)) continue;

        final day = '${departure.year}-${departure.month}-${departure.day}';
        final id = _stableId('trip:${trip.favoriteId}:$day');
        nextIds.add(id);
        await _plugin.zonedSchedule(
          id,
          l10n.notificationsFavoriteTripTitle,
          l10n.notificationsFavoriteTripBody(trip.toNameAr, departureTime),
          timezone.TZDateTime.from(reminder, timezone.local),
          _notificationDetails(l10n),
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
          androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
          payload: trip.favoriteId,
        );
      }
    }

    for (final oldId in previousIds) {
      final id = int.tryParse(oldId);
      if (id != null && !nextIds.contains(id)) await _plugin.cancel(id);
    }
    await _saveStringList(
      preferences,
      _scheduledTripIdsKey,
      nextIds.map((id) => '$id').toList(),
    );
  }

  static int reminderMinutes(SharedPreferences preferences) {
    final value = preferences.getInt(reminderMinutesKey);
    return const {5, 10, 30}.contains(value) ? value! : 10;
  }

  static Future<void> checkLocalFeedbackAlerts(
    SharedPreferences preferences,
  ) async {
    if (preferences.getBool(enabledKey) != true) return;
    final l10n = _localizations(preferences);

    final feedback = await LocalFeedbackRepository(preferences).loadAll();
    final trips = FavoritesService(preferences).loadTrips();
    if (feedback.isEmpty || trips.isEmpty) return;
    final now = DateTime.now();

    final stationsDataset = await ApiService(
      source: AssetTransitDataSource(path: ApiConfig.assetPath),
    ).fetchDataset();
    final stationLocations = {
      for (final station in stationsDataset.stations)
        if (station.hasCoordinates)
          station.id: LatLng(station.lat, station.lng),
    };
    final alerts = const FeedbackAlertService().findRepeatedIssues(
      feedback: feedback.where(
        (item) =>
            item.createdAt.isAfter(now.subtract(const Duration(minutes: 60))),
      ),
      stationLocations: stationLocations,
      minimumReports: AppConfig.feedbackAlertMinimumReports,
      maximumDiameterMeters: AppConfig.feedbackAlertMaximumDiameterMeters,
    );
    final favoriteLines = trips
        .map((trip) => _normalizeLine(trip.line))
        .toSet();
    final sentKeys =
        preferences.getStringList(_sentCrowdAlertsKey) ?? <String>[];
    for (final alert in alerts) {
      if (alert.issue != FeedbackIssue.crowded ||
          alert.lineId == null ||
          !favoriteLines.any(
            (line) => _sameLine(line, _normalizeLine(alert.lineId!)),
          )) {
        continue;
      }
      final reportIds = alert.feedbackIds.toList()..sort();
      final key = 'crowd:${alert.lineId}:${reportIds.join(',')}';
      if (sentKeys.contains(key)) continue;
      final id = _stableId(key);
      await _plugin.show(
        id,
        l10n.notificationsCrowdTitle,
        l10n.notificationsCrowdBody('${alert.count}', alert.lineId!),
        _notificationDetails(l10n),
        payload: alert.lineId,
      );
      sentKeys.add(key);
    }
    if (sentKeys.length > 100) {
      sentKeys.removeRange(0, sentKeys.length - 100);
    }
    if (sentKeys.isNotEmpty) {
      await _saveStringList(preferences, _sentCrowdAlertsKey, sentKeys);
    }
  }

  static Future<void> _initializeLocalPlugin() async {
    final preferences = await SharedPreferences.getInstance();
    final l10n = _localizations(preferences);
    if (!_localPluginInitialized) {
      timezone_data.initializeTimeZones();
      timezone.setLocalLocation(timezone.getLocation('Africa/Cairo'));
      await _plugin.initialize(
        const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
          iOS: DarwinInitializationSettings(),
        ),
      );
      _localPluginInitialized = true;
    }
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    await android?.createNotificationChannel(
      AndroidNotificationChannel(
        _channelId,
        l10n.notificationsChannelName,
        description: l10n.notificationsChannelDescription,
        importance: Importance.high,
      ),
    );
  }

  static AppLocalizations _localizations(SharedPreferences preferences) {
    final languageCode = preferences.getString(_languagePreferenceKey);
    final supportedLanguage =
        const {'ar', 'en', 'fr', 'de'}.contains(languageCode)
        ? languageCode!
        : 'ar';
    return lookupAppLocalizations(Locale(supportedLanguage));
  }

  static NotificationDetails _notificationDetails(AppLocalizations l10n) =>
      NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          l10n.notificationsChannelName,
          channelDescription: l10n.notificationsChannelDescription,
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: const DarwinNotificationDetails(),
      );

  static Future<void> _saveStringList(
    SharedPreferences preferences,
    String key,
    List<String> value,
  ) async {
    final saved = await preferences.setStringList(key, value);
    if (!saved) throw StateError('Could not save notification setting: $key');
  }

  static String _normalizeLine(String value) =>
      value.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');

  static bool _sameLine(String first, String second) =>
      first == second || first.endsWith(second) || second.endsWith(first);

  static int _stableId(String value) {
    var hash = 0x811c9dc5;
    for (final codeUnit in value.codeUnits) {
      hash = ((hash ^ codeUnit) * 0x01000193) & 0x7fffffff;
    }
    return hash;
  }
}

@pragma('vm:entry-point')
void notificationTaskDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    WidgetsFlutterBinding.ensureInitialized();
    try {
      await NotificationService._initializeLocalPlugin();
      final preferences = await SharedPreferences.getInstance();
      if (task != 'transitsync-alert-check' ||
          preferences.getBool(NotificationService.enabledKey) != true) {
        return true;
      }
      final trips = FavoritesService(preferences).loadTrips();
      await NotificationService.syncTripReminders(
        preferences: preferences,
        trips: trips,
      );
      await NotificationService.checkLocalFeedbackAlerts(preferences);
      return true;
    } on Exception catch (error, stackTrace) {
      debugPrint('Background transit alerts failed: $error\n$stackTrace');
      return false;
    }
  });
}
