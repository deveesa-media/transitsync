import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import '../../core/providers/transit_providers.dart';
import '../../core/theme/app_button.dart';
import '../../core/utils/context_extensions.dart';
import '../../core/widgets/app_map.dart';
import '../../core/widgets/app_field_shadow.dart';
import '../../core/widgets/station_name_label.dart';
import '../../core/widgets/transit_app_bar.dart';
import '../../theme/app_theme.dart';

class MapPickerScreen extends ConsumerStatefulWidget {
  const MapPickerScreen({super.key, this.initialLat, this.initialLng});

  final double? initialLat;
  final double? initialLng;

  @override
  ConsumerState<MapPickerScreen> createState() => _MapPickerScreenState();
}

class _MapPickerScreenState extends ConsumerState<MapPickerScreen> {
  final _searchController = TextEditingController();
  LatLng _center = const LatLng(28.65, 30.84);
  String _address = '';

  @override
  void initState() {
    super.initState();
    if (widget.initialLat != null &&
        widget.initialLng != null &&
        widget.initialLat != 0 &&
        widget.initialLng != 0) {
      _center = LatLng(widget.initialLat!, widget.initialLng!);
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _search() async {
    final query = _searchController.text.trim().toLowerCase();
    if (query.isEmpty) return;

    try {
      final stations = await ref.read(localNearbyStationsProvider.future);
      if (!mounted) return;
      final station = stations.where((station) {
        final name = stationDisplayName(
          context,
          station.name.of(context.langCode),
          fallbackName: station.name.of('en'),
        );
        return station.hasCoordinates &&
            station.latitude >= 22 &&
            station.latitude <= 31.5 &&
            station.longitude >= 24 &&
            station.longitude <= 36 &&
            isUsableStationName(name) &&
            (name.toLowerCase().contains(query) ||
                station.governorateId.toLowerCase().contains(query));
      }).firstOrNull;
      if (station == null) {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(context.l10n.placeNotFound)));
        }
        return;
      }
      final point = LatLng(station.latitude, station.longitude);
      final name = stationDisplayName(
        context,
        station.name.of(context.langCode),
        fallbackName: station.name.of('en'),
      );
      setState(() {
        _center = point;
        _address = name;
      });
      await AppMapControllerStore.instance.moveTo(
        latitude: point.latitude,
        longitude: point.longitude,
        zoom: 15,
      );
    } on Exception catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.mapPickerSearchFailure)),
        );
      }
    }
  }

  Future<void> _currentLocation() async {
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(context.l10n.locationDenied)));
      }
      return;
    }
    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
    );
    await AppMapControllerStore.instance.moveTo(
      latitude: position.latitude,
      longitude: position.longitude,
      zoom: 16,
    );
  }

  void _onMapTap(double latitude, double longitude) => setState(() {
    _center = LatLng(latitude, longitude);
    _address = '';
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: TransitAppBar(title: Text(l10n.manualLocationTitle)),
      body: SafeArea(
        top: false,
        child: Stack(
          children: [
            AppMap(
              initialLatitude: _center.latitude,
              initialLongitude: _center.longitude,
              initialZoom: 13,
              onTap: _onMapTap,
            ),
            Positioned(
              left: 16,
              right: 16,
              top: 12,
              child: Card(
                child: Row(
                  children: [
                    Expanded(
                      child: AppFieldShadow(
                        child: TextField(
                          controller: _searchController,
                          style: appTextFieldStyle(context),
                          decoration: InputDecoration(
                            hintText: l10n.mapPickerSearchHint,
                            filled: true,
                            contentPadding: const EdgeInsets.all(16),
                          ),
                          onSubmitted: (_) => _search(),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    AppButton.secondary(
                      onPressed: _search,
                      width: 48,
                      height: 48,
                      child: const Icon(Icons.search),
                    ),
                  ],
                ),
              ),
            ),
            const IgnorePointer(
              child: Center(
                child: Icon(
                  Icons.location_on,
                  color: AppColors.primary,
                  size: 48,
                  shadows: [
                    Shadow(color: AppColors.buttonShadow, blurRadius: 8),
                  ],
                ),
              ),
            ),
            Positioned(
              right: 16,
              bottom: 170,
              child: AppButton.dark(
                onPressed: _currentLocation,
                width: 52,
                height: 52,
                borderRadius: const BorderRadius.all(Radius.circular(26)),
                child: const Icon(Icons.my_location),
              ),
            ),
            Positioned(
              left: 16,
              right: 16,
              bottom: 16,
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _address.isEmpty
                            ? l10n.meetingPointLocationNotSet
                            : _address,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.cardTitle(
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${_center.latitude.toStringAsFixed(5)}, ${_center.longitude.toStringAsFixed(5)}',
                        style: AppTextStyles.caption(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 12),
                      AppButton.primary(
                        onPressed: () => Navigator.of(context).pop({
                          'lat': _center.latitude,
                          'lng': _center.longitude,
                          'address': _address,
                        }),
                        child: Text(l10n.mapPickerConfirm),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
