import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';

import '../../core/models/network.dart';
import '../../core/models/localized_text.dart';
import '../../core/models/trip.dart';
import '../../core/providers/nearby_stations_provider.dart';
import '../../core/providers/settings_provider.dart';
import '../../core/providers/transit_providers.dart';
import '../../core/services/location_service.dart';
import '../../core/services/trip_safety_service.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/context_extensions.dart';
import '../../core/widgets/bordered_card.dart';
import '../../core/widgets/app_field_shadow.dart';

class SafeTripCheckInCard extends ConsumerStatefulWidget {
  const SafeTripCheckInCard({
    super.key,
    required this.trip,
    required this.destinationId,
  });

  final Trip trip;
  final String? destinationId;

  @override
  ConsumerState<SafeTripCheckInCard> createState() =>
      _SafeTripCheckInCardState();
}

class _SafeTripCheckInCardState extends ConsumerState<SafeTripCheckInCard> {
  static const _timerInterval = Duration(seconds: 15);
  final _whatsApp = const WhatsAppMessageLauncher();
  StreamSubscription<LatLng>? _positionSubscription;
  Timer? _deadlineTimer;
  TripSafetyTracker? _tracker;
  String? _selectedPhone;
  LocationIssue? _locationIssue;
  bool _isTracking = false;
  bool _arrived = false;
  bool _delayed = false;

  @override
  void dispose() {
    _stopTrackingSources();
    super.dispose();
  }

  Station? _destination(List<Station> stations) {
    final id = widget.destinationId;
    if (id != null) {
      for (final station in stations) {
        if (station.id == id) {
          return _hasCoordinates(station) ? station : null;
        }
      }
      return null;
    }

    final lastLeg = widget.trip.legs.lastOrNull;
    if (lastLeg == null) return null;
    final matches = stations
        .where((station) => _sameName(lastLeg.to, station))
        .toList();
    return matches.length == 1 && _hasCoordinates(matches.single)
        ? matches.single
        : null;
  }

  bool _hasCoordinates(Station station) =>
      station.hasCoordinates &&
      station.latitude.isFinite &&
      station.longitude.isFinite &&
      station.latitude >= -90 &&
      station.latitude <= 90 &&
      station.longitude >= -180 &&
      station.longitude <= 180 &&
      (station.latitude != 0 || station.longitude != 0);

  bool _sameName(LocalizedText name, Station station) {
    for (final entry in name.values.entries) {
      final stationName = station.name.values[entry.key];
      if (stationName != null &&
          entry.value.trim().isNotEmpty &&
          entry.value.trim() == stationName.trim()) {
        return true;
      }
    }
    return false;
  }

  Future<void> _startTracking(Station destination) async {
    setState(() => _locationIssue = null);
    final location = ref.read(locationServiceProvider);
    try {
      await location.ensurePermission();
    } on LocationAccessException catch (error) {
      if (mounted) setState(() => _locationIssue = error.issue);
      return;
    }
    if (!mounted) return;

    _tracker = TripSafetyTracker(
      destination: LatLng(destination.latitude, destination.longitude),
      expectedArrival: DateTime.now().add(
        Duration(minutes: widget.trip.totalMinutes),
      ),
    );
    setState(() {
      _isTracking = true;
      _arrived = false;
      _delayed = false;
    });
    _positionSubscription = location.positionStream().listen(
      _onPosition,
      onError: (Object error) {
        final issue = switch (error) {
          LocationServiceDisabledException() => LocationIssue.serviceDisabled,
          PermissionDeniedException() => LocationIssue.permissionDenied,
          _ => LocationIssue.positionUnavailable,
        };
        if (!mounted) return;
        _stopTrackingSources();
        setState(() {
          _isTracking = false;
          _locationIssue = issue;
        });
      },
    );
    _deadlineTimer = Timer.periodic(_timerInterval, (_) => _checkDeadline());
  }

  void _onPosition(LatLng position) {
    final event = _tracker?.updatePosition(position);
    if (event != TripSafetyEvent.arrived || !mounted) return;
    _stopTrackingSources();
    setState(() {
      _isTracking = false;
      _arrived = true;
      _delayed = false;
    });
  }

  void _checkDeadline() {
    final event = _tracker?.checkDeadline(DateTime.now());
    if (event != TripSafetyEvent.delayed || !mounted) return;
    setState(() => _delayed = true);
  }

  void _stopTrackingSources() {
    _deadlineTimer?.cancel();
    _deadlineTimer = null;
    final subscription = _positionSubscription;
    _positionSubscription = null;
    if (subscription != null) unawaited(subscription.cancel());
  }

  void _stopTracking() {
    _stopTrackingSources();
    setState(() {
      _isTracking = false;
      _arrived = false;
      _delayed = false;
      _tracker = null;
    });
  }

  Future<void> _openWhatsApp(String message) async {
    final l10n = context.l10n;
    final preferences = ref.read(preferencesServiceProvider);
    final selectedPhone =
        _selectedPhone ?? preferences.trustedContacts.firstOrNull?.phone;
    final phone = selectedPhone == null || selectedPhone.isEmpty
        ? null
        : selectedPhone;
    bool opened;
    try {
      opened = await _whatsApp.open(message: message, phoneNumber: phone);
    } on PlatformException {
      opened = false;
    }
    if (!mounted) return;
    if (opened) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(l10n.safeTripWhatsAppUnavailable),
        action: SnackBarAction(
          label: l10n.safeTripCopyMessage,
          onPressed: () => unawaited(_copyMessage(message)),
        ),
      ),
    );
  }

  Future<void> _copyMessage(String message) async {
    try {
      await Clipboard.setData(ClipboardData(text: message));
    } on PlatformException {
      if (mounted) _showMessage(context.l10n.safeTripCopyFailure);
      return;
    }
    if (mounted) _showMessage(context.l10n.safeTripMessageCopied);
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final stationState = ref.watch(stationsProvider);
    final destination = switch (stationState) {
      AsyncData(:final value) => _destination(value),
      _ => null,
    };
    final contacts = ref.watch(preferencesServiceProvider).trustedContacts;
    final selectedPhone =
        contacts.any((contact) => contact.phone == _selectedPhone)
        ? _selectedPhone!
        : contacts.firstOrNull?.phone ?? '';

    return BorderedCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.sm,
        children: [
          Text(l10n.safeTripTitle, style: context.text.titleLarge),
          Text(l10n.safeTripLocalLocationNotice, style: context.text.bodySmall),
          Text(
            l10n.safeTripManualSendNotice,
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          if (contacts.isNotEmpty)
            AppFieldShadow(
              child: DropdownButtonFormField<String>(
                initialValue: selectedPhone,
                decoration: InputDecoration(labelText: l10n.safeTripRecipient),
                items: [
                  DropdownMenuItem(
                    value: '',
                    child: Text(l10n.safeTripNoNumber),
                  ),
                  for (final contact in contacts)
                    DropdownMenuItem(
                      value: contact.phone,
                      child: Text('${contact.name} · ${contact.phone}'),
                    ),
                ],
                onChanged: _isTracking || _arrived || _delayed
                    ? null
                    : (phone) => setState(() => _selectedPhone = phone),
              ),
            )
          else
            Text(l10n.safeTripNoNumber, style: context.text.bodySmall),
          if (destination == null)
            Text(
              l10n.safeTripDestinationUnavailable,
              style: context.text.bodyMedium?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            )
          else if (_arrived)
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.sm,
              children: [
                Text(
                  l10n.safeTripArrived(destination.name.of(context.langCode)),
                  style: context.text.titleMedium,
                ),
                FilledButton.icon(
                  onPressed: () => _openWhatsApp(l10n.safeTripArrivalMessage),
                  icon: const Icon(Icons.chat_outlined),
                  label: Text(l10n.safeTripOpenWhatsApp),
                ),
              ],
            )
          else if (_delayed)
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.sm,
              children: [
                Text(l10n.safeTripLatePrompt, style: context.text.titleMedium),
                FilledButton.icon(
                  onPressed: () => _openWhatsApp(l10n.safeTripLateMessage),
                  icon: const Icon(Icons.chat_outlined),
                  label: Text(l10n.safeTripOpenWhatsApp),
                ),
              ],
            )
          else if (_isTracking)
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.sm,
              children: [
                Text(
                  l10n.safeTripTracking(widget.trip.totalMinutes),
                  style: context.text.bodyMedium,
                ),
                OutlinedButton(
                  onPressed: _stopTracking,
                  child: Text(l10n.safeTripStopTracking),
                ),
              ],
            )
          else
            FilledButton.icon(
              onPressed: () => _startTracking(destination),
              icon: const Icon(Icons.shield_outlined),
              label: Text(l10n.safeTripStartTracking),
            ),
          if (_locationIssue != null)
            Text(
              l10n.safeTripLocationUnavailable,
              style: context.text.bodyMedium?.copyWith(
                color: context.colors.error,
              ),
            ),
        ],
      ),
    );
  }
}
