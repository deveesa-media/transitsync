import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_spacing.dart';
import '../../core/utils/context_extensions.dart';
import '../../core/widgets/bordered_card.dart';
import '../firestore_admin_provider.dart';
import '../firestore_admin_service.dart';
import '../widgets/admin_page.dart';

Map<String, double>? coordinatesFromGoogleMapsUrl(String value) {
  final uri = Uri.tryParse(value.trim());
  if (uri == null ||
      (uri.scheme != 'https' && uri.scheme != 'http') ||
      !_isGoogleMapsHost(uri.host)) {
    return null;
  }

  final url = value.trim();
  final atCoordinates = RegExp(r'@(-?\d+(?:\.\d+)?),(-?\d+(?:\.\d+)?)')
      .firstMatch(url);
  if (atCoordinates != null) {
    return _validCoordinates(atCoordinates.group(1), atCoordinates.group(2));
  }

  final latitude = RegExp(r'!3d(-?\d+(?:\.\d+)?)').firstMatch(url)?.group(1);
  final longitude = RegExp(r'!4d(-?\d+(?:\.\d+)?)').firstMatch(url)?.group(1);
  if (latitude != null && longitude != null) {
    return _validCoordinates(latitude, longitude);
  }

  for (final parameter in const ['q', 'query', 'll', 'destination']) {
    final pair = uri.queryParameters[parameter]?.split(',');
    if (pair != null && pair.length == 2) {
      final coordinates = _validCoordinates(pair[0], pair[1]);
      if (coordinates != null) return coordinates;
    }
  }
  return null;
}

bool _isGoogleMapsHost(String host) {
  final normalized = host.toLowerCase();
  return normalized == 'google.com' ||
      normalized.endsWith('.google.com') ||
      normalized == 'google.com.eg' ||
      normalized.endsWith('.google.com.eg') ||
      normalized.endsWith('.google.co.uk') ||
      normalized == 'maps.app.goo.gl' ||
      normalized == 'goo.gl';
}

Map<String, double>? _validCoordinates(
  String? rawLatitude,
  String? rawLongitude,
) {
  final latitude = double.tryParse(rawLatitude?.trim() ?? '');
  final longitude = double.tryParse(rawLongitude?.trim() ?? '');
  if (latitude == null ||
      longitude == null ||
      !latitude.isFinite ||
      !longitude.isFinite ||
      latitude < -90 ||
      latitude > 90 ||
      longitude < -180 ||
      longitude > 180) {
    return null;
  }
  return {'lat': latitude, 'lng': longitude};
}

class PendingCoordinatesScreen extends ConsumerWidget {
  const PendingCoordinatesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stations = ref.watch(firestoreAdminStationsProvider);
    final l10n = context.l10n;
    return AdminPage(
      title: l10n.adminMissingCoordsTitle,
      children: [
        Text(l10n.adminPendingCoordinatesInstructions),
        stations.when(
          data: (items) {
            final pending = items
                .where((station) => station.needsCoordinates)
                .toList(growable: false);
            if (pending.isEmpty) {
              return Text(l10n.adminPendingCoordinatesEmpty);
            }
            return Column(
              children: [
                Text(
                  l10n.adminPendingCoordinatesCount(
                    context.localizeDigits('${pending.length}'),
                  ),
                ),
                for (final station in pending)
                  _PendingCoordinateCard(
                    key: ValueKey<String>('pending_coordinates_${station.id}'),
                    station: station,
                  ),
              ],
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stackTrace) {
            debugPrint('Loading pending-coordinate stations failed: $error');
            return Text(
              l10n.adminCouldNotLoadStations,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            );
          },
        ),
      ],
    );
  }
}

class _PendingCoordinateCard extends ConsumerStatefulWidget {
  const _PendingCoordinateCard({required this.station, super.key});

  final AdminStationRecord station;

  @override
  ConsumerState<_PendingCoordinateCard> createState() =>
      _PendingCoordinateCardState();
}

class _PendingCoordinateCardState
    extends ConsumerState<_PendingCoordinateCard> {
  final _linkController = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _linkController.dispose();
    super.dispose();
  }

  Future<void> _saveCoordinates() async {
    final coordinates = coordinatesFromGoogleMapsUrl(_linkController.text);
    if (coordinates == null) {
      _showMessage(context.l10n.adminCoordinatesUrlError);
      return;
    }

    setState(() => _saving = true);
    try {
      await ref
          .read(firestoreAdminServiceProvider)
          .saveStation(
            widget.station.withCoordinates(
              latitude: coordinates['lat']!,
              longitude: coordinates['lng']!,
            ),
            existingId: widget.station.id,
          );
      if (mounted) {
        _showMessage(context.l10n.adminCoordinatesSaved(widget.station.name));
      }
    } catch (error) {
      debugPrint('Saving station coordinates failed: $error');
      if (mounted) _showMessage(context.l10n.adminCoordinatesSaveError);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) => BorderedCard(
    key: ValueKey<String>('pending_coordinate_card_${widget.station.id}'),
    margin: const EdgeInsets.only(bottom: AppSpacing.sm),
    padding: const EdgeInsets.all(AppSpacing.md),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.sm,
      children: [
        Text(
          widget.station.name,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        Text(
          _modeLabel(
            context,
            widget.station.transportType ?? widget.station.lineId,
          ),
        ),
        TextField(
          key: ValueKey<String>('pending_coordinate_link_${widget.station.id}'),
          controller: _linkController,
          keyboardType: TextInputType.url,
          decoration: InputDecoration(
            labelText: context.l10n.adminGoogleMapsLink,
          ),
        ),
        FilledButton.icon(
          key: ValueKey<String>('pending_coordinate_save_${widget.station.id}'),
          onPressed: _saving ? null : _saveCoordinates,
          icon: _saving
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.location_on_outlined),
          label: Text(context.l10n.adminSaveCoordinates),
        ),
      ],
    ),
  );
}

String _modeLabel(BuildContext context, String mode) => switch (mode) {
  'train' => context.l10n.modeTrain,
  'metro' => context.l10n.modeMetro,
  'monorail' => context.l10n.modeMonorail,
  'lrt' => context.l10n.modeElectricTrain,
  'brt' => context.l10n.modeBrt,
  'tram' => context.l10n.modeTram,
  _ => mode,
};
