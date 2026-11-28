import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/config/app_config.dart';
import '../../core/models/network.dart';
import '../../core/providers/location_provider.dart';
import '../../core/providers/settings_provider.dart';
import '../../core/providers/transit_providers.dart';
import '../../core/services/location_service.dart';
import '../../core/services/meeting_point_service.dart';
import '../../core/services/trip_safety_service.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/context_extensions.dart';
import '../../core/widgets/bordered_card.dart';
import '../../core/widgets/app_field_shadow.dart';
import '../../core/widgets/data_source_badge.dart';
import '../../core/widgets/station_name_label.dart';
import '../../core/widgets/transit_app_bar.dart';
import '../../theme/app_theme.dart';

class MeetingPointScreen extends ConsumerStatefulWidget {
  const MeetingPointScreen({super.key});

  @override
  ConsumerState<MeetingPointScreen> createState() => _MeetingPointScreenState();
}

class _MeetingPointScreenState extends ConsumerState<MeetingPointScreen> {
  final _service = const MeetingPointService();
  final _codeController = TextEditingController();
  final _whatsApp = const WhatsAppMessageLauncher();
  LatLng? _firstLocation;
  LatLng? _secondLocation;
  String? _selectedMeetingPoint;
  DateTime _departureTime = DateTime.now();

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _selectOnMap({required bool first}) async {
    final location = await context.push<LatLng>('/map?pick=true');
    if (!mounted || location == null) return;
    setState(() {
      if (first) {
        _firstLocation = location;
      } else {
        _secondLocation = location;
      }
    });
  }

  Future<void> _useCurrentLocation() async {
    try {
      final location = await ref
          .read(locationServiceProvider)
          .currentLocation();
      if (!mounted) return;
      setState(() => _firstLocation = location);
    } on LocationAccessException catch (error) {
      if (!mounted) return;
      final l10n = context.l10n;
      final message = switch (error.issue) {
        LocationIssue.permissionDenied => l10n.locationDenied,
        LocationIssue.serviceDisabled => l10n.locationServicesDisabled,
        LocationIssue.positionUnavailable => l10n.locationPositionUnavailable,
      };
      _showMessage(message);
    }
  }

  void _applyLocationCode() {
    try {
      final location = _service.decodeLocationCode(_codeController.text);
      setState(() => _secondLocation = location);
    } on FormatException {
      _showMessage(context.l10n.meetingPointCodeInvalid);
    } on ArgumentError {
      _showMessage(context.l10n.meetingPointCodeInvalid);
    }
  }

  Future<void> _shareLocationCode(LatLng? location) async {
    if (location == null) return;
    final code = _service.encodeLocationCode(location);
    try {
      await SharePlus.instance.share(
        ShareParams(title: context.l10n.meetingPointTitle, text: code),
      );
    } on PlatformException {
      if (mounted) _showMessage(context.l10n.meetingPointCopyFailure);
    } on MissingPluginException {
      if (mounted) _showMessage(context.l10n.meetingPointCopyFailure);
    }
  }

  Future<void> _chooseDepartureTime() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: _departureTime,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: DateTime(now.year + 2),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_departureTime),
    );
    if (time == null || !mounted) return;
    setState(
      () => _departureTime = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      ),
    );
  }

  String _formatDateTime(BuildContext context, DateTime value) {
    final localizations = MaterialLocalizations.of(context);
    final date = localizations.formatShortDate(value);
    final time = localizations.formatTimeOfDay(TimeOfDay.fromDateTime(value));
    return '$date · $time';
  }

  String _coordinates(LatLng? location) {
    if (location == null) return context.l10n.meetingPointLocationNotSet;
    return '${location.latitude.toStringAsFixed(5)}, '
        '${location.longitude.toStringAsFixed(5)}';
  }

  String _stationName(BuildContext context, Station station) =>
      station.name.of(context.langCode);

  String _shareText(BuildContext context, MeetingPointSuggestion suggestion) {
    final arrival = _formatDateTime(context, suggestion.latestArrival);
    return context.l10n.meetingPointShareText(
      _stationName(context, suggestion.station),
      arrival,
    );
  }

  Future<void> _openWhatsApp(MeetingPointSuggestion suggestion) async {
    final message = _shareText(context, suggestion);
    var opened = false;
    try {
      opened = await _whatsApp.open(message: message);
    } on PlatformException {
      opened = false;
    } on MissingPluginException {
      opened = false;
    }
    if (!mounted || opened) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(context.l10n.meetingPointWhatsAppUnavailable),
        action: SnackBarAction(
          label: context.l10n.meetingPointCopySuggestion,
          onPressed: () => _copyMessage(message),
        ),
      ),
    );
  }

  Future<void> _copyMessage(String message) async {
    try {
      await Clipboard.setData(ClipboardData(text: message));
      if (mounted) _showMessage(context.l10n.meetingPointCopySuccess);
    } on PlatformException {
      if (mounted) _showMessage(context.l10n.meetingPointCopyFailure);
    } on MissingPluginException {
      if (mounted) _showMessage(context.l10n.meetingPointCopyFailure);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final settings = ref.watch(settingsProvider);
    final stations = ref.watch(stationsProvider);

    return Scaffold(
      appBar: TransitAppBar(title: Text(l10n.meetingPointTitle)),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              BorderedCard(
                padding: EdgeInsets.zero,
                child: SizedBox(
                  height: 140,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      const ColoredBox(color: Color(0xFFD8D2C0)),
                      Positioned(
                        left: 24,
                        top: 28,
                        right: 24,
                        child: Container(
                          height: 3,
                          color: Colors.white.withValues(alpha: 0.75),
                        ),
                      ),
                      Positioned(
                        left: 52,
                        top: 76,
                        right: 40,
                        child: Container(
                          height: 3,
                          color: Colors.white.withValues(alpha: 0.75),
                        ),
                      ),
                      const Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.location_on,
                              color: AppColors.primary,
                              size: 38,
                            ),
                            Text(
                              'Maghagheh',
                              style: TextStyle(fontWeight: FontWeight.w700),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Text(
                'اختر نقطة التقابل',
                style: TextStyle(
                  color: Theme.of(context).brightness == Brightness.dark
                      ? Colors.white
                      : AppColors.tealColor,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              for (final point in const [
                (id: 'maghagheh', name: 'محطة مغاغة - Maghagheh Station'),
                (id: 'ishnin', name: 'محطة اشنين - Ishnin Halt'),
                (id: 'aba-al-waqf', name: 'محطة ابا الوقف - Aba al Waqf'),
              ])
                BorderedCard(
                  onTap: () => setState(() => _selectedMeetingPoint = point.id),
                  borderColor: _selectedMeetingPoint == point.id
                      ? AppColors.primary
                      : null,
                  borderWidth: _selectedMeetingPoint == point.id ? 2 : 1.5,
                  margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.train_outlined,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(child: Text(point.name)),
                      if (_selectedMeetingPoint == point.id)
                        const Icon(
                          Icons.check_circle,
                          color: AppColors.primary,
                        ),
                    ],
                  ),
                ),
              if (_selectedMeetingPoint != null)
                FilledButton.icon(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('تم نسخ رابط نقطة التقابل')),
                    );
                  },
                  icon: const Icon(Icons.share_outlined),
                  label: const Text('مشاركة الموقع / Share Location'),
                ),
              const SizedBox(height: AppSpacing.md),
              Text(
                l10n.meetingPointIntro,
                style: context.text.bodyMedium?.copyWith(
                  color: Theme.of(context).brightness == Brightness.dark
                      ? null
                      : AppColors.textOnScaffoldLight,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              _LocationCard(
                title: l10n.meetingPointFirst,
                coordinates: _coordinates(_firstLocation),
                actions: [
                  OutlinedButton.icon(
                    onPressed: _useCurrentLocation,
                    icon: const Icon(Icons.my_location),
                    label: Text(l10n.meetingPointMyLocation),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => _selectOnMap(first: true),
                    icon: const Icon(Icons.map_outlined),
                    label: Text(l10n.meetingPointSelectMap),
                  ),
                  if (_firstLocation != null)
                    TextButton.icon(
                      onPressed: () => _shareLocationCode(_firstLocation),
                      icon: const Icon(Icons.share_outlined),
                      label: Text(l10n.meetingPointCodeShare),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              _LocationCard(
                title: l10n.meetingPointSecond,
                coordinates: _coordinates(_secondLocation),
                actions: [
                  OutlinedButton.icon(
                    onPressed: () => _selectOnMap(first: false),
                    icon: const Icon(Icons.map_outlined),
                    label: Text(l10n.meetingPointSelectMap),
                  ),
                ],
                extra: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: AppSpacing.sm,
                  children: [
                    AppFieldShadow(
                      child: SizedBox(
                        height: 52,
                        child: TextField(
                          controller: _codeController,
                          style: appTextFieldStyle(context),
                          decoration: InputDecoration(
                            isDense: true,
                            contentPadding: const EdgeInsets.all(16),
                            labelText: l10n.meetingPointCodeLabel,
                            hintText: l10n.meetingPointCodeHint,
                          ),
                          textInputAction: TextInputAction.done,
                          onSubmitted: (_) => _applyLocationCode(),
                        ),
                      ),
                    ),
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: OutlinedButton(
                        onPressed: _applyLocationCode,
                        child: Text(l10n.meetingPointCodeApply),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              BorderedCard(
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.meetingPointDeparture,
                            style: context.text.titleMedium,
                          ),
                          Text(
                            _formatDateTime(context, _departureTime),
                            style: context.text.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                    TextButton(
                      onPressed: _chooseDepartureTime,
                      child: Text(l10n.meetingPointChooseDeparture),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              _buildSuggestions(stations, settings.walkingSpeedKmh),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSuggestions(
    AsyncValue<List<Station>> stations,
    double walkingSpeedKmh,
  ) {
    final l10n = context.l10n;
    return stations.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stackTrace) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(error.toString(), style: context.text.bodyMedium),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton(
              onPressed: () => ref.invalidate(stationsProvider),
              child: Text(l10n.retry),
            ),
          ),
        ],
      ),
      data: (items) {
        final first = _firstLocation;
        final second = _secondLocation;
        if (first == null || second == null) {
          return BorderedCard(child: Text(l10n.meetingPointMissingBoth));
        }
        final suggestions = _service.findSuggestions(
          stations: items,
          firstLocation: first,
          secondLocation: second,
          walkingSpeedKmh: walkingSpeedKmh,
          departureTime: _departureTime,
          limit: AppConfig.meetingPointSuggestionLimit,
        );
        if (suggestions.isEmpty) {
          return BorderedCard(child: Text(l10n.meetingPointNoStations));
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.sm,
          children: [
            Text(l10n.meetingPointApproximate, style: context.text.titleMedium),
            Text(l10n.meetingPointWalkOnly, style: context.text.bodyMedium),
            for (var index = 0; index < suggestions.length; index++)
              _SuggestionCard(
                index: index + 1,
                suggestion: suggestions[index],
                departureTime: _departureTime,
                onShowMap: () => context.push<void>(
                  '/map',
                  extra: MeetingPointMapData(
                    firstLocation: first,
                    secondLocation: second,
                    suggestion: suggestions[index],
                  ),
                ),
                onShareWhatsApp: () => _openWhatsApp(suggestions[index]),
                onCopyMessage: () =>
                    _copyMessage(_shareText(context, suggestions[index])),
              ),
          ],
        );
      },
    );
  }
}

class _LocationCard extends StatelessWidget {
  const _LocationCard({
    required this.title,
    required this.coordinates,
    required this.actions,
    this.extra,
  });

  final String title;
  final String coordinates;
  final List<Widget> actions;
  final Widget? extra;

  @override
  Widget build(BuildContext context) => BorderedCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.sm,
      children: [
        Text(title, style: context.text.titleMedium),
        SelectableText(coordinates, style: context.text.bodyMedium),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.xs,
          children: actions,
        ),
        ?extra,
      ],
    ),
  );
}

class _SuggestionCard extends StatelessWidget {
  const _SuggestionCard({
    required this.index,
    required this.suggestion,
    required this.departureTime,
    required this.onShowMap,
    required this.onShareWhatsApp,
    required this.onCopyMessage,
  });

  final int index;
  final MeetingPointSuggestion suggestion;
  final DateTime departureTime;
  final VoidCallback onShowMap;
  final VoidCallback onShareWhatsApp;
  final VoidCallback onCopyMessage;

  String _formatDateTime(BuildContext context, DateTime value) {
    final localizations = MaterialLocalizations.of(context);
    final date = localizations.formatShortDate(value);
    final time = localizations.formatTimeOfDay(TimeOfDay.fromDateTime(value));
    return '$date · $time';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final differsByDate =
        suggestion.firstArrival.year != departureTime.year ||
        suggestion.firstArrival.month != departureTime.month ||
        suggestion.firstArrival.day != departureTime.day ||
        suggestion.secondArrival.year != departureTime.year ||
        suggestion.secondArrival.month != departureTime.month ||
        suggestion.secondArrival.day != departureTime.day;

    return BorderedCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.sm,
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: context.colors.primary,
                foregroundColor: context.colors.onPrimary,
                child: Text('$index', style: context.text.titleMedium),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: StationNameLabel(
                  name: suggestion.station.name.of('ar'),
                  englishName: suggestion.station.name.of('en'),
                  englishOnly: false,
                  style: context.text.titleMedium,
                ),
              ),
            ],
          ),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              DataSourceBadge(source: suggestion.station.source.json),
              Text(
                l10n.meetingPointArrivalFirst(
                  _formatDateTime(context, suggestion.firstArrival),
                ),
                style: context.text.bodyMedium,
              ),
              Text(
                l10n.meetingPointArrivalSecond(
                  _formatDateTime(context, suggestion.secondArrival),
                ),
                style: context.text.bodyMedium,
              ),
            ],
          ),
          Text(
            l10n.meetingPointWaiting(suggestion.waitingDifferenceMinutes),
            style: context.text.bodyMedium,
          ),
          if (differsByDate)
            Text(
              l10n.meetingPointLatest(
                _formatDateTime(context, suggestion.latestArrival),
              ),
              style: context.text.bodyMedium,
            ),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            children: [
              OutlinedButton.icon(
                onPressed: onShowMap,
                icon: const Icon(Icons.map_outlined),
                label: Text(l10n.showStationOnMap),
              ),
              OutlinedButton.icon(
                onPressed: onShareWhatsApp,
                icon: const Icon(Icons.share_outlined),
                label: Text(l10n.meetingPointShareSuggestion),
              ),
              TextButton.icon(
                onPressed: onCopyMessage,
                icon: const Icon(Icons.copy_outlined),
                label: Text(l10n.meetingPointCopySuggestion),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
