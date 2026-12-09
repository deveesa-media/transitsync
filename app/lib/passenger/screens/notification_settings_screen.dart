import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/motion/motion_tokens.dart';
import '../../core/providers/settings_provider.dart';
import '../../core/services/local_transit_services.dart';
import '../../core/services/notification_service.dart';
import '../../core/utils/context_extensions.dart';
import '../../core/widgets/transit_app_bar.dart';

class NotificationSettingsScreen extends ConsumerStatefulWidget {
  const NotificationSettingsScreen({super.key});

  @override
  ConsumerState<NotificationSettingsScreen> createState() =>
      _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState
    extends ConsumerState<NotificationSettingsScreen> {
  late final _preferences = ref.read(sharedPreferencesProvider);
  late bool _enabled =
      _preferences.getBool(NotificationService.enabledKey) ?? false;
  late int _reminderMinutes = NotificationService.reminderMinutes(_preferences);
  bool _saving = false;

  Future<void> _setEnabled(bool enabled) async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      if (enabled && !await NotificationService.requestPermissions()) {
        await NotificationService.cancelBackgroundChecks();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(context.l10n.notificationPermissionNotice)),
          );
        }
        return;
      }

      final saved = await _preferences.setBool(
        NotificationService.enabledKey,
        enabled,
      );
      if (!saved) throw StateError('Could not save notification preference');
      if (enabled) {
        await NotificationService.initialize();
      }
      await NotificationService.syncTripReminders(
        preferences: _preferences,
        trips: FavoritesService(_preferences).loadTrips(),
      );
      if (!enabled) await NotificationService.cancelBackgroundChecks();
      if (mounted) setState(() => _enabled = enabled);
      if (enabled) {
        await NotificationService.checkLocalFeedbackAlerts(_preferences);
      }
    } on Exception catch (error, stackTrace) {
      debugPrint('Updating notification settings failed: $error\n$stackTrace');
      if (mounted) {
        setState(() {
          _enabled =
              _preferences.getBool(NotificationService.enabledKey) ?? false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(context.l10n.notificationSettingsUpdateFailed),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _setReminderMinutes(int minutes) async {
    if (_saving || !const {5, 10, 30}.contains(minutes)) return;
    setState(() => _saving = true);
    try {
      final saved = await _preferences.setInt(
        NotificationService.reminderMinutesKey,
        minutes,
      );
      if (!saved) throw StateError('Could not save reminder time');
      await NotificationService.syncTripReminders(
        preferences: _preferences,
        trips: FavoritesService(_preferences).loadTrips(),
      );
      if (mounted) setState(() => _reminderMinutes = minutes);
    } on Exception catch (error, stackTrace) {
      debugPrint('Updating the trip reminder time failed: $error\n$stackTrace');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.notificationReminderSaveFailed)),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: TransitAppBar(title: Text(l10n.notificationsSettingsTitle)),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.notificationsEnabled),
              subtitle: Text(l10n.notificationsEnabledSubtitle),
              value: _enabled,
              onChanged: _saving ? null : _setEnabled,
            ),
            const SizedBox(height: 20),
            Text(
              l10n.notificationReminderBeforeTrip,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                for (final minutes in const [5, 10, 30])
                  ChoiceChip(
                    chipAnimationStyle: MotionTokens.noAnimationChipStyle,
                    label: Text(l10n.notificationReminderMinutes(minutes)),
                    selected: _reminderMinutes == minutes,
                    onSelected: !_enabled || _saving
                        ? null
                        : (_) => _setReminderMinutes(minutes),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(l10n.notificationScheduleDisclaimer),
              ),
            ),
            if (_saving)
              const Padding(
                padding: EdgeInsets.only(top: 12),
                child: Center(child: CircularProgressIndicator()),
              ),
          ],
        ),
      ),
    );
  }
}
